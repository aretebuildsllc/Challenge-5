import SpriteKit
import SwiftUI

final class BoardScene: SKScene {
    private let nodeLayer = SKNode()
    private let pathLayer = SKNode()
    private let tokenLayer = SKNode()
    private let destinationLayer = SKNode()

    private var renderedNodeIDs: Set<Int> = []
    private var renderedPathKeys: Set<String> = []
    private var tokenNodes: [UUID: SKShapeNode] = [ : ]
    private var destinationMarker: SKShapeNode?
    
    override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .resizeFill
        backgroundColor = UIColor(red: 0.08, green: 0.11, blue: 0.16, alpha: 1.0)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        guard children.isEmpty else { return }
        
        addChild(pathLayer)
        addChild(nodeLayer)
        addChild(destinationLayer)
        addChild(tokenLayer)
    }
    
    func render(nodes: [BoardNode], players: [Player], destinationNodeID: Int) {
        renderPaths(for: nodes)
        renderBoardNodes(nodes)
        renderDestinationMarker(nodes: nodes, destinationNodeID: destinationNodeID)
        renderTokens(nodes: nodes, players: players)
    }
    
    private func renderPaths(for nodes: [BoardNode]) {
        let map = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })
        
        for node in nodes {
            for connectionID in node.connections {
                guard let target = map[connectionID] else { continue }
                let pathKey = [node.id, connectionID].sorted().map(String.init).joined(separator: "-")
                guard renderedPathKeys.insert(pathKey).inserted else { continue }
                
                let path = CGMutablePath()
                path.move(to: node.position)
                path.addLine(to: target.position)
                
                let shape = SKShapeNode(path: path)
                shape.strokeColor = UIColor(white: 1.0, alpha: 0.16)
                shape.lineWidth = 12
                shape.lineCap = .round
                shape.glowWidth = 1
                pathLayer.addChild(shape)
            }
        }
    }
    
    private func renderBoardNodes(_ nodes: [BoardNode]) {
        for node in nodes {
            guard renderedNodeIDs.insert(node.id).inserted else { continue }
            
            let circle = SKShapeNode(circleOfRadius: 20)
            circle.position = node.position
            circle.fillColor = UIColor(node.type.color)
            circle.strokeColor = UIColor.white.withAlphaComponent(0.18)
            circle.lineWidth = 4
            circle.name = "node-\(node.id)"
            
            let label = SKLabelNode(text: "\(node.id)")
            label.fontName = "AvenirNext-Bold"
            label.fontSize = 14
            label.fontColor = .white
            label.verticalAlignmentMode = .center
            circle.addChild(label)
            
            nodeLayer.addChild(circle)
            
        }
    }
    
    private func renderDestinationMarker(nodes: [BoardNode], destinationNodeID: Int) {
        guard let destinationNode = nodes.first(where: { $0.id == destinationNodeID }) else { return }
        
        if destinationMarker == nil {
            let marker = SKShapeNode(circleOfRadius: 34)
            marker.strokeColor = UIColor.systemYellow
            marker.lineWidth = 6
            marker.fillColor = .clear
            marker.glowWidth = 10
            destinationLayer.addChild(marker)
            destinationMarker = marker
        }
        
        destinationMarker?.position = destinationNode.position
    }
    
    private func renderTokens(nodes: [BoardNode], players: [Player]) {
        let map = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })
        let groupedPlayers = Dictionary(grouping: players, by: \.currentNode)
        
        for player in players {
            guard let boardNode = map[player.currentNode] else { continue }
            let peers = groupedPlayers[player.currentNode] ?? [player]
            let index = peers.firstIndex(where: { $0.id == player.id}) ?? 0
            let targetPosition = tokenPosition(for: boardNode.position, index: index)
            
            let tokenNode: SKShapeNode
            if let existing = tokenNodes[player.id] {
                tokenNode = existing
            } else {
                let newToken = SKShapeNode(circleOfRadius: 14)
                newToken.fillColor = UIColor(player.tokenColor)
                newToken.strokeColor = .white
                newToken.lineWidth = 3
                newToken.position = targetPosition
                tokenLayer.addChild(newToken)
                tokenNodes[player.id] = newToken
                tokenNode = newToken
            }
            
            let moveAction = SKAction.move(to: targetPosition, duration: 0.25)
            moveAction.timingMode = .easeInEaseOut
            tokenNode.run(moveAction)
        }
    }
    
    private func tokenPosition(for origin: CGPoint, index: Int) -> CGPoint {
        let offsets = [
            CGPoint(x: -28, y : 28),
            CGPoint(x: 28, y : 28),
            CGPoint(x: -28, y : -28),
            CGPoint(x: 28, y : -28),
            CGPoint(x: -42, y : 0),
            CGPoint(x: 42, y : 0)
        ]
        
        let safeIndex = min(index, offsets.count - 1)
        return CGPoint(
            x: origin.x + offsets[safeIndex].x,
            y: origin.y + offsets[safeIndex].y
        )
    }
}
