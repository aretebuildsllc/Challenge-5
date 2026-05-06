import Foundation
import Combine

// MARK: - Space Type
enum SpaceType {
    case go
    case points
    case penalty
    case pothole
    case chance
    case busRoute
    case miniGame
    case miniGameAlt
    case spiritAward
    case cornerStore
}

// MARK: - Board Space
struct BoardSpace: Identifiable {
    let id: Int
    let type: SpaceType
    let route: Route
    var landmark: Landmark? = nil
}

// MARK: - Route
enum Route: String, CaseIterable, Codable {
    case woodward   = "Woodward"
    case michigan   = "Michigan Ave"
    case gratiot    = "Gratiot"
    case jefferson  = "Jefferson"
    case fort       = "Fort"
    case grandRiver = "Grand River"
}

// MARK: - Landmark
enum Landmark: String {
    case foxTheatre       = "Fox Theatre"
    case hartPlaza        = "Hart Plaza"
    case belleIsle        = "Belle Isle"
    case mexicantown      = "Mexicantown"
    case ambassadorBridge = "Ambassador Bridge"
}

// MARK: - Chance Card
struct ChanceCard: Identifiable {
    let id: UUID = UUID()
    let description: String
    let effect: ChanceEffect
}

enum ChanceEffect {
    case gainPoints(Int)
    case losePoints(Int)
    case moveForward(Int)
    case moveBack(Int)
    case skipTurn
    case gainItem(StoreItem)
    case triggerMiniGame
}

// MARK: - Store Item
enum StoreItem: String, CaseIterable, Codable {
    case cursedTurn    = "Cursed Turn"
    case turnCancel    = "Turn Cancel"
    case gameOnDemand  = "Game on Demand"
    case freeGas       = "Free Gas"
    case blackSuburban = "Black Suburban"
    
    var description: String {
        switch self {
        case .cursedTurn:    return "Choose a player to move back 1-3 spaces"
        case .turnCancel:    return "Cancel another player's turn"
        case .gameOnDemand:  return "Trigger a mini game on demand"
        case .freeGas:       return "Choose up to 6 spaces to move"
        case .blackSuburban: return "Immune to 1 pothole"
        }
    }
    
    var cost: Int { return 20 }
}

// MARK: - Game Phase
enum GamePhase {
    case setup
    case rolling
    case moving
    case landedOnSpace
    case miniGame
    case miniGameAlt
    case cornerStore
    case endOfRound
    case gameOver
}

// MARK: - Game State
class GameState: ObservableObject {
    
    // MARK: - Published
    @Published var players: [Player] = []
    @Published var currentPlayerIndex: Int = 0
    @Published var currentRound: Int = 1
    @Published var phase: GamePhase = .setup
    @Published var lastRoll: Int = 0
    @Published var activeChanceCard: ChanceCard? = nil
    @Published var winner: Player? = nil
    @Published var message: String = ""
    @Published var showPointsFlash: Bool = false
    @Published var lastPointsEarned: Int = 0
    @Published var landingState: LandingState = .none
    @Published var chanceMoveTrigger: Int = 0
    @Published var currentSpiritPosition: CGPoint = CGPoint(x: 860, y: 300)
    @Published var showSpiritReveal: Bool = false
    
    // MARK: - Constants
    let totalRounds: Int = 8
    let startingPoints: Int = 10
    let spiritAwardBaseCost: Int = 35
    
    // MARK: - Computed
    var currentPlayer: Player {
        players[currentPlayerIndex]
    }
    
    var isCornerStoreOpen: Bool {
        currentRound > 1 && currentRound % 2 != 0
    }
    
    var spiritAwardCost: Int {
        spiritAwardBaseCost + ((currentRound - 1) * 10)
    }
    
    var isBusRouteOpen: Bool {
        currentRound >= 2
    }
    
    var isLastRound: Bool {
        currentRound == totalRounds
    }
    
    // MARK: - Setup
    func setupGame(playerNames: [String]) {
        // Assign routes top-to-bottom, left-to-right
        // so players start at visible GO nodes
        let routes: [Route] = [
            .fort,        // top center
            .gratiot,     // top right
            .jefferson,   // far right
            .grandRiver,  // left middle
            .michigan,    // bottom left
            .woodward     // bottom center
        ]
        players = playerNames.enumerated().map { index, name in
            var player = Player(name: name)
            player.route = routes[index % routes.count]
            player.score = startingPoints
            player.spaceIndex = 0
            return player
        }
        currentPlayerIndex = 0
        currentRound = 1
        phase = .rolling
        message = "\(currentPlayer.name)'s turn — Roll!"
    }

    
    // MARK: - Roll
    func roll() {
        guard phase == .rolling else { return }
        lastRoll = Int.random(in: 1...6)
        phase = .moving
        moveCurrentPlayer(spaces: lastRoll)
    }
    
    // MARK: - Move
    func moveCurrentPlayer(spaces: Int) {
        guard currentPlayerIndex < players.count else { return }
        players[currentPlayerIndex].spaceIndex += spaces
        phase = .landedOnSpace
        handleLanding()
    }
    
    // MARK: - Landing Logic
    func handleLanding() {
        guard currentPlayerIndex < players.count else {
            advanceTurn()
            return
        }
        
        let player = currentPlayer
        
        guard let route = player.route,
              let routeDef = RouteMap.allRoutes.first(where: {
                  $0.route == route
              }) else {
            advanceTurn()
            return
        }
        
        // Cap space index at route end
        if players[currentPlayerIndex].spaceIndex >= routeDef.spaces.count {
            players[currentPlayerIndex].spaceIndex = routeDef.spaces.count - 1
        }
        
        let spaceIndex = players[currentPlayerIndex].spaceIndex
        let space = routeDef.spaces[spaceIndex]
        
        // Check crossing point
        if let crossingRoute = detectCrossing(for: players[currentPlayerIndex]) {
            landingState = .crossingPoint(route, crossingRoute)
            return
        }
        
        switch space.type {
            
        case .go:
            message = "\(player.name) passed GO!"
            advanceTurn()
            
        case .points:
            players[currentPlayerIndex].score += 10
            lastPointsEarned = 10
            showPointsFlash = true
            message = "\(player.name) earned +10 points!"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.showPointsFlash = false
                self.advanceTurn()
            }
            
        case .penalty:
            players[currentPlayerIndex].score = max(0, player.score - 5)
            lastPointsEarned = -5
            showPointsFlash = true
            message = "\(player.name) lost 5 points!"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.showPointsFlash = false
                self.advanceTurn()
            }
            
        case .pothole:
            if players[currentPlayerIndex].hasBlackSuburban {
                players[currentPlayerIndex].hasBlackSuburban = false
                message = "\(player.name) used Black Suburban — pothole avoided!"
                advanceTurn()
            } else {
                players[currentPlayerIndex].skipNextTurn = true
                message = "🚧 POTHOLE! \(player.name) skips next turn!"
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    self.advanceTurn()
                }
            }
            
        case .chance:
            if let card = ChanceCard.deck.randomElement() {
                applyChanceEffect(card.effect)
                landingState = .chanceCard(card)
            } else {
                advanceTurn()
            }
            
        case .busRoute:
            // Check if Spirit Award is here this round
            let currentPos = routeDef.spaces[spaceIndex].position
            let spiritPos = currentSpiritPosition
            let dx = currentPos.x - spiritPos.x
            let dy = currentPos.y - spiritPos.y
            let dist = sqrt(dx*dx + dy*dy)
            
            if dist < 30 {
                // Spirit Award is at this arrival space
                landingState = .spiritAward(spiritAwardCost)
            } else if isBusRouteOpen {
                let stops = buildBusStops(for: player)
                landingState = .busRoute(stops)
            } else {
                message = "You reached the inner ring! Bus routes open Round 2."
                advanceTurn()
            }
            
        case .miniGame:
            phase = .miniGame
            message = "\(player.name) landed on Query Combat!"
            
        case .miniGameAlt:
            phase = .miniGameAlt
            message = "\(player.name) landed on Mimics & Mystery!"
            
        case .spiritAward:
            landingState = .spiritAward(spiritAwardCost)
            
        case .cornerStore:
            if isCornerStoreOpen {
                phase = .cornerStore
                message = "Corner Store is open!"
            } else {
                message = "Corner Store opens on odd rounds after Round 1."
                advanceTurn()
            }
        }
    }
    
    // MARK: - Crossing Detection
    func detectCrossing(for player: Player) -> Route? {
        guard let currentRoute = player.route,
              let routeDef = RouteMap.allRoutes.first(where: {
                  $0.route == currentRoute
              }) else { return nil }
        
        let spaceIndex = min(player.spaceIndex, routeDef.spaces.count - 1)
        let space = routeDef.spaces[spaceIndex]
        let currentPosition = space.position
        
        if space.type == .busRoute {
            for otherRoute in RouteMap.allRoutes {
                if otherRoute.route == currentRoute { continue }
                return otherRoute.route
            }
        }
        
        let threshold: CGFloat = 55
        for otherRoute in RouteMap.allRoutes {
            if otherRoute.route == currentRoute { continue }
            for otherSpace in otherRoute.spaces {
                let dx = currentPosition.x - otherSpace.position.x
                let dy = currentPosition.y - otherSpace.position.y
                let distance = sqrt(dx*dx + dy*dy)
                if distance < threshold {
                    return otherRoute.route
                }
            }
        }
        return nil
    }
    
    // MARK: - Chance Cards
    func drawChanceCard() {
        let cards = ChanceCard.deck
        activeChanceCard = cards.randomElement()
        guard let card = activeChanceCard else { return }
        applyChanceEffect(card.effect)
    }
    
    func applyChanceEffect(_ effect: ChanceEffect) {
        switch effect {
        case .gainPoints(let pts):
            players[currentPlayerIndex].score += pts
            message = "Chance: +\(pts) points!"
            advanceTurn()
            
        case .losePoints(let pts):
            players[currentPlayerIndex].score = max(0, currentPlayer.score - pts)
            message = "Chance: -\(pts) points!"
            advanceTurn()
            
        case .moveForward(let spaces):
            guard let index = players.firstIndex(where: {
                $0.id == currentPlayer.id
            }) else { return }
            guard let route = players[index].route,
                  let routeDef = RouteMap.allRoutes.first(where: {
                      $0.route == route
                  }) else { return }
            let newIndex = min(players[index].spaceIndex + spaces, routeDef.spaces.count - 1)
            players[index].spaceIndex = newIndex
            chanceMoveTrigger += 1
            message = "Chance: Move forward \(spaces) spaces!"
            advanceTurn()
            
        case .moveBack(let spaces):
            guard let index = players.firstIndex(where: {
                $0.id == currentPlayer.id
            }) else { return }
            let newIndex = max(0, players[index].spaceIndex - spaces)
            players[index].spaceIndex = newIndex
            chanceMoveTrigger += 1
            message = "Chance: Move back \(spaces) spaces!"
            advanceTurn()
            
        case .skipTurn:
            players[currentPlayerIndex].skipNextTurn = true
            message = "Chance: Skip your next turn!"
            advanceTurn()
            
        case .gainItem(let item):
            if players[currentPlayerIndex].items.count < 3 {
                players[currentPlayerIndex].items.append(item)
                message = "Chance: You got a \(item.rawValue)!"
            } else {
                message = "Chance: Inventory full — item lost!"
            }
            advanceTurn()
            
        case .triggerMiniGame:
            phase = .miniGame
            message = "Chance: Mini game time!"
        }
    }
    
    // MARK: - Turn Advancement
    func advanceTurn() {
        let nextIndex = (currentPlayerIndex + 1) % players.count
        
        if nextIndex == 0 {
            endRound()
            return
        }
        
        currentPlayerIndex = nextIndex
        phase = .rolling
        
        if players[currentPlayerIndex].skipNextTurn {
            players[currentPlayerIndex].skipNextTurn = false
            message = "🚧 \(currentPlayer.name) hit a pothole last turn — skipping!"
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                self.advanceTurn()
            }
            return
        }
        
        message = "\(currentPlayer.name)'s turn — Roll!"
    }

    
    // MARK: - Round End
    func endRound() {
        if currentRound >= totalRounds {
            endGame()
            return
        }
        currentRound += 1
        currentPlayerIndex = 0
        phase = .endOfRound
        
        let pool = RouteMap.spiritAwardPool
        currentSpiritPosition = pool.randomElement() ?? pool[0]
        showSpiritReveal = true
        
        message = "Round \(currentRound) starting!"
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.showSpiritReveal = false
            self.phase = .rolling
            self.message = "\(self.currentPlayer.name)'s turn — Roll!"
        }
    }
    
    // MARK: - Game Over
    func endGame() {
        phase = .gameOver
        let eligible = players.filter { $0.spiritAwards >= 1 }
        if eligible.isEmpty {
            winner = players.sorted { $0.score > $1.score }.first
            message = "\(winner?.name ?? "Someone") wins on points!"
            return
        }
        winner = eligible.sorted {
            if $0.spiritAwards != $1.spiritAwards {
                return $0.spiritAwards > $1.spiritAwards
            }
            return $0.score > $1.score
        }.first
        message = "\(winner?.name ?? "Someone") wins Ryver City!"
    }
    
    // MARK: - Public
    func nextTurn() { advanceTurn() }
    
    func space(for player: Player) -> BoardSpace? { return nil }
    
    // MARK: - Landing State
    func dismissLanding() {
        landingState = .none
        phase = .rolling
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.advanceTurn()
        }
    }
    
    func stayOnRoute() {
        landingState = .none
        advanceTurn()
    }
    
    func switchRoute(to route: Route) {
        guard let index = players.firstIndex(where: {
            $0.id == currentPlayer.id
        }) else { return }
        players[index].route = route
        landingState = .none
        advanceTurn()
    }
    
    func takeBus(to stop: BusStop) {
        guard let index = players.firstIndex(where: {
            $0.id == currentPlayer.id
        }) else { return }
        players[index].route = stop.route
        players[index].spaceIndex = stop.spaceIndex
        landingState = .none
        advanceTurn()
    }
    
    func purchaseSpiritAward() {
        guard let index = players.firstIndex(where: {
            $0.id == currentPlayer.id
        }) else { return }
        players[index].score -= spiritAwardCost
        players[index].spiritAwards += 1
        message = "\(players[index].name) got a Spirit of Detroit! ⭐"
        landingState = .none
        endRound()
    }
    
    func useItem(_ item: StoreItem) {
        guard let index = players.firstIndex(where: {
            $0.id == currentPlayer.id
        }) else { return }
        players[index].items.removeAll { $0 == item }
        landingState = .none
        
        switch item {
        case .freeGas:
            phase = .rolling
            message = "\(currentPlayer.name) used Free Gas — choose up to 6 spaces!"
        case .blackSuburban:
            players[index].hasBlackSuburban = true
            message = "\(currentPlayer.name) activated Black Suburban!"
            advanceTurn()
        case .cursedTurn:
            message = "\(currentPlayer.name) used Cursed Turn!"
            advanceTurn()
        case .turnCancel:
            message = "\(currentPlayer.name) cancelled a turn!"
            advanceTurn()
        case .gameOnDemand:
            phase = .miniGame
        }
    }
    
    func buildBusStops(for player: Player) -> [BusStop] {
        guard let currentRoute = player.route else { return [] }
        var stops: [BusStop] = []
        for routeDef in RouteMap.allRoutes {
            if routeDef.route == currentRoute { continue }
            for (index, space) in routeDef.spaces.enumerated() {
                if space.type == .busRoute || space.type == .miniGame || space.type == .miniGameAlt {
                    stops.append(BusStop(
                        route: routeDef.route,
                        spaceIndex: index,
                        landmark: space.landmark
                    ))
                }
            }
        }
        return stops
    }
}

// MARK: - Chance Card Deck
extension ChanceCard {
    static let deck: [ChanceCard] = [
        ChanceCard(description: "Eastern Market is poppin — gain 20 points!", effect: .gainPoints(20)),
        ChanceCard(description: "Pothole on Gratiot — lose 10 points!", effect: .losePoints(10)),
        ChanceCard(description: "Caught the People Mover — move forward 3!", effect: .moveForward(3)),
        ChanceCard(description: "Construction on Woodward — move back 2!", effect: .moveBack(2)),
        ChanceCard(description: "DTE outage — skip your next turn!", effect: .skipTurn),
        ChanceCard(description: "Found a Black Suburban — immune to next pothole!", effect: .gainItem(.blackSuburban)),
        ChanceCard(description: "Ambassador Bridge is open — gain 15 points!", effect: .gainPoints(15)),
        ChanceCard(description: "Parking ticket downtown — lose 5 points!", effect: .losePoints(5)),
        ChanceCard(description: "Free gas at the corner store!", effect: .gainItem(.freeGas)),
        ChanceCard(description: "Mini game challenge incoming!", effect: .triggerMiniGame),
    ]
}
