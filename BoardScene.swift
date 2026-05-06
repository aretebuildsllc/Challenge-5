import SpriteKit
import SwiftUI

class BoardScene: SKScene {
    
    // MARK: - Properties
    weak var gameState: GameState?
    var spaceNodes: [String: SKShapeNode] = [:]
    var playerTokens: [UUID: SKShapeNode] = [:]
    var activeSpiritNode: SKShapeNode?
    
    // MARK: - Setup
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 0.96, alpha: 1)
        setupBoard()
    }
    
    func setupBoard() {
        removeAllChildren()
        setupBackground()
        drawSpaces()
        drawWoodwardCenter()
        drawSpecialSpaces()
        printAllSpaceCoordinates()
    }

    func setupBackground() {
        let background = SKSpriteNode(imageNamed: "board_background")
        background.position = CGPoint(x: 960, y: 540)
        background.size = CGSize(width: 1920, height: 1080)
        background.zPosition = -1
        addChild(background)
    }
    
    // MARK: - River
    func drawRiver() {
        let riverPath = CGMutablePath()
        riverPath.move(to: CGPoint(x: 900, y: 660))
        riverPath.addCurve(
            to: CGPoint(x: 1300, y: 700),
            control1: CGPoint(x: 1000, y: 720),
            control2: CGPoint(x: 1150, y: 740)
        )
        riverPath.addCurve(
            to: CGPoint(x: 1400, y: 800),
            control1: CGPoint(x: 1350, y: 720),
            control2: CGPoint(x: 1400, y: 760)
        )
        riverPath.addLine(to: CGPoint(x: 1920, y: 800))
        riverPath.addLine(to: CGPoint(x: 1920, y: 1080))
        riverPath.addLine(to: CGPoint(x: 600, y: 1080))
        riverPath.addCurve(
            to: CGPoint(x: 900, y: 660),
            control1: CGPoint(x: 700, y: 900),
            control2: CGPoint(x: 800, y: 760)
        )
        riverPath.closeSubpath()
        
        let river = SKShapeNode(path: riverPath)
        river.fillColor = UIColor(red: 0.53, green: 0.75, blue: 0.95, alpha: 0.6)
        river.strokeColor = UIColor(red: 0.40, green: 0.65, blue: 0.88, alpha: 0.8)
        river.lineWidth = 2
        river.zPosition = 0
        addChild(river)
        
        // River label
        let label = SKLabelNode(text: "DETROIT RIVER")
        label.fontSize = 20
        label.fontColor = UIColor(red: 0.20, green: 0.45, blue: 0.70, alpha: 1)
        label.fontName = "Courier-Bold"
        label.position = CGPoint(x: 1150, y: 820)
        label.zPosition = 1
        addChild(label)
    }
    
    // MARK: - Outer Ring
    func drawOuterRing() {
        let path = CGMutablePath()
        let points = RouteMap.outerRing
        guard !points.isEmpty else { return }
        path.move(to: points[0])
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        
        let ring = SKShapeNode(path: path)
        ring.strokeColor = UIColor(white: 0.75, alpha: 0.5)
        ring.lineWidth = 2
        ring.zPosition = 1
        addChild(ring)
    }
    
    // MARK: - Middle Ring
    func drawMiddleRing() {
        let path = CGMutablePath()
        let points = RouteMap.middleRing
        guard !points.isEmpty else { return }
        path.move(to: points[0])
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        
        let ring = SKShapeNode(path: path)
        ring.strokeColor = UIColor(white: 0.65, alpha: 0.4)
        ring.lineWidth = 2
        ring.zPosition = 1
        addChild(ring)
    }
    
    // MARK: - Route Lines
    func drawRouteLines() {
        // Each route terminates at a slightly offset point
        // around Woodward center — prevents crowding
        let terminalOffsets: [Route: CGPoint] = [
            .fort:       CGPoint(x: 860, y: 560),
            .gratiot:    CGPoint(x: 940, y: 530),
            .jefferson:  CGPoint(x: 950, y: 490),
            .michigan:   CGPoint(x: 870, y: 580),
            .grandRiver: CGPoint(x: 800, y: 530),
            .woodward:   CGPoint(x: 810, y: 510),
        ]
        
        for routeDef in RouteMap.allRoutes {
            let path = CGMutablePath()
            guard let first = routeDef.spaces.first else { continue }
            path.move(to: first.position)
            
            for space in routeDef.spaces.dropFirst() {
                path.addLine(to: space.position)
            }
            
            let terminal = terminalOffsets[routeDef.route] ?? RouteMap.woodwardPosition
            path.addLine(to: terminal)
            
            let (r, g, b) = routeDef.color
            let line = SKShapeNode(path: path)
            line.strokeColor = UIColor(red: r, green: g, blue: b, alpha: 0.7)
            line.lineWidth = 6
            line.zPosition = 1
            addChild(line)
        }
    }

    
    // MARK: - Bus Routes
    func drawBusRoutes() {
        drawBusPath(
            points: RouteMap.orangeBusConnections,
            color: UIColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 0.8)
        )
        drawBusPath(
            points: RouteMap.purpleBusConnections,
            color: UIColor(red: 0.5, green: 0.2, blue: 0.8, alpha: 0.8)
        )
    }
    
    func drawBusPath(points: [CGPoint], color: UIColor) {
        guard points.count > 1 else { return }
        let path = CGMutablePath()
        path.move(to: points[0])
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        
        let line = SKShapeNode(path: path)
        line.strokeColor = color
        line.lineWidth = 4
        line.lineCap = .round
        line.zPosition = 2
        
        let dashPattern: [CGFloat] = [12, 6]
        line.strokeColor = color
        addChild(line)
    }
    
    // MARK: - Spaces
    func drawSpaces() {
        for routeDef in RouteMap.allRoutes {
            for (index, space) in routeDef.spaces.enumerated() {
                let key = "\(routeDef.route.rawValue)_\(index)"
                let isGO = space.type == .go
                let isMiniGame = space.type == .miniGame || space.type == .miniGameAlt
                let isLarge = space.type == .spiritAward
                let radius: CGFloat = isGO ? 28 : isMiniGame ? 28 : isLarge ? 30 : 22
                
                let node = SKShapeNode(circleOfRadius: radius)
                node.position = space.position
                node.fillColor = spaceUIColor(space.color)
                node.strokeColor = UIColor(white: 1, alpha: 0.7)
                node.lineWidth = 3
                node.zPosition = 3
                node.name = key
                addChild(node)
                spaceNodes[key] = node
                
                if isGO {
                    let label = SKLabelNode(text: "GO")
                    label.fontSize = 13
                    label.fontColor = .white
                    label.fontName = "Courier-Bold"
                    label.verticalAlignmentMode = .center
                    label.zPosition = 4
                    node.addChild(label)
                }
                
                if let landmark = space.landmark {
                    let emoji = SKLabelNode(text: landmarkEmoji(landmark))
                    emoji.fontSize = 16
                    emoji.position = CGPoint(x: 0, y: 26)
                    emoji.zPosition = 4
                    node.addChild(emoji)
                }
            }
        }
    }

    
    // MARK: - Woodward Center
    func drawWoodwardCenter() {
        let center = SKShapeNode(circleOfRadius: 28)
        center.position = RouteMap.woodwardPosition
        center.fillColor = UIColor(red: 0.83, green: 0.63, blue: 0.09, alpha: 1)
        center.strokeColor = UIColor(white: 1, alpha: 0.8)
        center.lineWidth = 3
        center.zPosition = 4
        
        let label = SKLabelNode(text: "W")
        label.fontSize = 22
        label.fontColor = .white
        label.fontName = "Courier-Bold"
        label.verticalAlignmentMode = .center
        label.zPosition = 5
        center.addChild(label)
        addChild(center)
    }
    
    // MARK: - Special Spaces
    func drawSpecialSpaces() {
        // Belle Isle
        let belleIsle = SKShapeNode(circleOfRadius: 20)
        belleIsle.position = RouteMap.belleIslePosition
        belleIsle.fillColor = UIColor(red: 0.95, green: 0.5, blue: 0.6, alpha: 1)
        belleIsle.strokeColor = .white
        belleIsle.lineWidth = 2
        belleIsle.zPosition = 3
        belleIsle.name = "belleIsle"
        
        let biLabel = SKLabelNode(text: "🌉")
        biLabel.fontSize = 16
        biLabel.position = CGPoint(x: 0, y: 22)
        biLabel.zPosition = 4
        belleIsle.addChild(biLabel)
        
        let biText = SKLabelNode(text: "Belle Isle")
        biText.fontSize = 12
        biText.fontColor = UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1)
        biText.fontName = "Courier-Bold"
        biText.position = CGPoint(x: 0, y: -32)
        biText.zPosition = 4
        belleIsle.addChild(biText)
        addChild(belleIsle)
        
        // Canada
        let canada = SKShapeNode(circleOfRadius: 18)
        canada.position = RouteMap.canadaPosition
        canada.fillColor = UIColor(red: 0.8, green: 0.07, blue: 0.07, alpha: 1)
        canada.strokeColor = .white
        canada.lineWidth = 2
        canada.zPosition = 3
        canada.name = "canada"
        
        let caText = SKLabelNode(text: "Canada")
        caText.fontSize = 11
        caText.fontColor = UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1)
        caText.fontName = "Courier-Bold"
        caText.position = CGPoint(x: 0, y: -28)
        caText.zPosition = 4
        canada.addChild(caText)
        addChild(canada)
    }
    
    // MARK: - Spirit Award
    func revealSpiritAward(at position: CGPoint) {
        activeSpiritNode?.removeFromParent()
        
        let node = SKShapeNode(circleOfRadius: 26)
        node.position = position
        node.fillColor = UIColor(red: 0.05, green: 0.20, blue: 0.70, alpha: 1)
        node.strokeColor = UIColor(red: 0.83, green: 0.63, blue: 0.09, alpha: 1)
        node.lineWidth = 3
        node.zPosition = 4
        node.name = "spiritAward"
        
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.6),
            SKAction.scale(to: 1.0, duration: 0.6)
        ])
        node.run(SKAction.repeatForever(pulse))
        
        let emoji = SKLabelNode(text: "⭐")
        emoji.fontSize = 18
        emoji.verticalAlignmentMode = .center
        emoji.zPosition = 5
        node.addChild(emoji)
        
        addChild(node)
        activeSpiritNode = node
    }
    
    // MARK: - Region Labels
    func drawRegionLabels() {
        let regions: [(String, CGPoint)] = [
            ("WEST SIDE", CGPoint(x: 220, y: 400)),
            ("EAST SIDE", CGPoint(x: 1280, y: 300)),
            ("DEARBORN", CGPoint(x: 400, y: 800)),
            ("DOWNTOWN", CGPoint(x: 820, y: 60)),
            ("SOUTHWEST", CGPoint(x: 400, y: 600)),
        ]
        
        for (name, position) in regions {
            let label = SKLabelNode(text: name)
            label.fontSize = 20
            label.fontColor = UIColor(white: 0.55, alpha: 1)
            label.fontName = "Courier-Bold"
            label.position = position
            label.zPosition = 1
            addChild(label)
        }
    }
    
    // MARK: - Player Tokens
    func addPlayerTokens(players: [Player]) {
        // Remove existing tokens first
        playerTokens.values.forEach { $0.removeFromParent() }
        playerTokens.removeAll()
        
        for (index, player) in players.enumerated() {
            
            // Outer halo ring
            let halo = SKShapeNode(circleOfRadius: 40)
            halo.fillColor = .clear
            halo.strokeColor = playerUIColor(index: index)
            halo.lineWidth = 3
            halo.alpha = 0.5
            halo.zPosition = 5
            
            let haloPulse = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.8, duration: 0.6),
                SKAction.fadeAlpha(to: 0.2, duration: 0.6)
            ])
            halo.run(SKAction.repeatForever(haloPulse))
            
            // Main token
            let token = SKShapeNode(circleOfRadius: 30)
            token.lineWidth = 5
            token.fillColor = playerUIColor(index: index)
            token.strokeColor = .white
            token.zPosition = 6
            token.name = "token_\(player.id)"
            
            // Player initial
            let initial = SKLabelNode(
                text: String(player.name.prefix(1)).uppercased()
            )
            initial.fontSize = 20
            initial.fontColor = .white
            initial.fontName = "Courier-Bold"
            initial.verticalAlignmentMode = .center
            initial.zPosition = 7
            token.addChild(initial)
            
            let nameLabel = SKLabelNode(text: player.name.prefix(3).uppercased())
            nameLabel.fontSize = 12
            nameLabel.fontColor = .white
            nameLabel.fontName = "Courier-Bold"
            nameLabel.position = CGPoint(x: 0, y: -42)
            nameLabel.zPosition = 7
            token.addChild(nameLabel)

            
            // Position at GO
            var startPosition = RouteMap.woodwardPosition
            if let route = player.route,
               let routeDef = RouteMap.allRoutes.first(where: {
                   $0.route == route
               }),
               let goSpace = routeDef.spaces.first {
                startPosition = goSpace.position
            }
            
            // Offset tokens so they don't stack
            let col = index % 3
            let row = index / 3
            let offsetX = CGFloat(col - 1) * 24
            let offsetY = CGFloat(row) * 24
            
            token.position = CGPoint(
                x: startPosition.x + offsetX,
                y: startPosition.y + offsetY
            )
            halo.position = token.position
            
            addChild(halo)
            addChild(token)
            playerTokens[player.id] = token
        }
    }



    
    // MARK: - Move Token
    func moveToken(
        for player: Player,
        through positions: [CGPoint],
        completion: @escaping () -> Void
    ) {
        guard let token = playerTokens[player.id] else {
            completion()
            return
        }
        
        // Find the halo (sibling node)
        let halo = children.first {
            $0 != token &&
            $0 is SKShapeNode &&
            abs($0.position.x - token.position.x) < 5 &&
            abs($0.position.y - token.position.y) < 5 &&
            $0.zPosition == 5
        }
        
        var actions: [SKAction] = []
        var haloActions: [SKAction] = []
        
        for position in positions {
            let move = SKAction.move(to: position, duration: 0.4)
            move.timingMode = .easeInEaseOut
            let bounce = SKAction.sequence([
                SKAction.scale(to: 1.3, duration: 0.1),
                SKAction.scale(to: 1.0, duration: 0.1)
            ])
            actions.append(SKAction.group([move, bounce]))
            haloActions.append(SKAction.move(to: position, duration: 0.4))
        }
        
        let done = SKAction.run { completion() }
        actions.append(done)
        
        token.run(SKAction.sequence(actions))
        halo?.run(SKAction.sequence(haloActions))
    }

    
    // MARK: - Highlight Active Player
    func highlightToken(for playerID: UUID) {
        for (id, token) in playerTokens {
            token.removeAction(forKey: "pulse")
            token.setScale(1.0)
            if id == playerID {
                let pulse = SKAction.sequence([
                    SKAction.scale(to: 1.25, duration: 0.4),
                    SKAction.scale(to: 1.0, duration: 0.4)
                ])
                token.run(SKAction.repeatForever(pulse), withKey: "pulse")
                token.zPosition = 8
            } else {
                token.zPosition = 6
            }
        }
    }
    
    func flashSpace(route: Route, index: Int) {
        let key = "\(route.rawValue)_\(index)"
        guard let node = spaceNodes[key] else { return }
        
        let flash = SKAction.sequence([
            SKAction.scale(to: 1.5, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.15),
            SKAction.scale(to: 1.3, duration: 0.1),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        node.run(flash)
    }

    
    // MARK: - Route Illumination
    func illuminateRoute(for player: Player) {
        guard let route = player.route,
              let routeDef = RouteMap.allRoutes.first(where: {
                  $0.route == route
              }) else { return }
        
        // Dim all route lines first
        for child in children {
            if let line = child as? SKShapeNode {
                if line.name == nil {
                    line.alpha = 0.3
                }
            }
        }
        
        // Draw illuminated route for active player
        let path = CGMutablePath()
        guard let first = routeDef.spaces.first else { return }
        path.move(to: first.position)
        
        for space in routeDef.spaces.dropFirst() {
            path.addLine(to: space.position)
        }
        path.addLine(to: RouteMap.woodwardPosition)
        
        let (r, g, b) = routeDef.color
        
        // Glow effect — thick dim line behind
        let glowLine = SKShapeNode(path: path)
        glowLine.strokeColor = UIColor(red: r, green: g, blue: b, alpha: 0.3)
        glowLine.lineWidth = 16
        glowLine.zPosition = 1
        glowLine.name = "activeGlow"
        addChild(glowLine)
        
        // Sharp active line on top
        let activeLine = SKShapeNode(path: path)
        activeLine.strokeColor = UIColor(red: r, green: g, blue: b, alpha: 1.0)
        activeLine.lineWidth = 6
        activeLine.zPosition = 2
        activeLine.name = "activeLine"
        addChild(activeLine)
        
        // Pulse animation on active line
        let pulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.6, duration: 0.6),
            SKAction.fadeAlpha(to: 1.0, duration: 0.6)
        ])
        activeLine.run(SKAction.repeatForever(pulse))
    }

    func clearRouteIllumination() {
        // Remove previous illumination
        children
            .filter { $0.name == "activeGlow" || $0.name == "activeLine" }
            .forEach { $0.removeFromParent() }
        
        // Restore all lines to full opacity
        for child in children {
            if let line = child as? SKShapeNode, line.name == nil {
                line.alpha = 1.0
            }
        }
    }

    
    // MARK: - Helpers
    func spaceUIColor(_ color: SpaceColor) -> UIColor {
        let (r, g, b) = color.rgb
        return UIColor(red: r, green: g, blue: b, alpha: 1)
    }
    
    func playerUIColor(index: Int) -> UIColor {
        let colors: [UIColor] = [
            UIColor(red: 0.13, green: 0.60, blue: 0.13, alpha: 1),
            UIColor(red: 0.80, green: 0.13, blue: 0.13, alpha: 1),
            UIColor(red: 0.10, green: 0.10, blue: 0.60, alpha: 1),
            UIColor(red: 0.60, green: 0.13, blue: 0.60, alpha: 1),
            UIColor(red: 0.13, green: 0.50, blue: 0.60, alpha: 1),
            UIColor(red: 0.83, green: 0.63, blue: 0.09, alpha: 1),
        ]
        return colors[index % colors.count]
    }
    
    func landmarkEmoji(_ landmark: Landmark) -> String {
        switch landmark {
        case .foxTheatre:        return "🎭"
        case .hartPlaza:         return "⛲"
        case .belleIsle:         return "🌉"
        case .mexicantown:       return "🌮"
        case .ambassadorBridge:  return "🌁"
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        print("TAP: x: \(Int(location.x)), y: \(Int(location.y))")
    }
    
    func printAllSpaceCoordinates() {
        for routeDef in RouteMap.allRoutes {
            print("=== \(routeDef.label) ===")
            for (index, space) in routeDef.spaces.enumerated() {
                print("Space \(index): \(space.type) at (\(Int(space.position.x)), \(Int(space.position.y)))")
            }
        }
    }

    func drawDebugGrid() {
        // Draw grid every 100px
        for x in stride(from: 0, through: 1920, by: 200) {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: CGFloat(x), y: 0))
            path.addLine(to: CGPoint(x: CGFloat(x), y: 1080))
            let line = SKShapeNode(path: path)
            line.strokeColor = UIColor.red.withAlphaComponent(0.3)
            line.lineWidth = 1
            line.zPosition = 10
            addChild(line)
            
            let label = SKLabelNode(text: "\(x)")
            label.fontSize = 16
            label.fontColor = .red
            label.position = CGPoint(x: CGFloat(x), y: 1060)
            label.zPosition = 11
            addChild(label)
        }
        
        for y in stride(from: 0, through: 1080, by: 100) {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: CGFloat(y)))
            path.addLine(to: CGPoint(x: 1920, y: CGFloat(y)))
            let line = SKShapeNode(path: path)
            line.strokeColor = UIColor.blue.withAlphaComponent(0.3)
            line.lineWidth = 1
            line.zPosition = 10
            addChild(line)
            
            let label = SKLabelNode(text: "\(y)")
            label.fontSize = 16
            label.fontColor = .blue
            label.position = CGPoint(x: 20, y: CGFloat(y))
            label.zPosition = 11
            addChild(label)
        }
    }

}
