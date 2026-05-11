import Foundation
import Observation

@MainActor
@Observable
final class GameState {
    private(set) var players: [Player]
    private(set) var boardNodes: [BoardNode]
    private(set) var destinationNodeID: Int
    private(set) var currentPlayerIndex: Int
    private(set) var gamePhase: GamePhase
    private(set) var lastSpinValue: Int?
    private(set) var statusMessage: String

    private let initialPlayers: [Player]
    private let initialBoardNodes: [BoardNode]
    private let initialDestinationNodeID: Int

    init(
        players: [Player]? = nil,
        boardNodes: [BoardNode]? = nil,
        destinationNodeID: Int? = nil
    ) {
        let resolvedPlayers = players ?? [
            Player(name: "Player 1", currentNode: 0, colorName: "teal"),
            Player(name: "Player 2", currentNode: 0, colorName: "orange"),
            Player(name: "Player 3", currentNode: 0, colorName: "pink"),
            Player(name: "Player 4", currentNode: 0, colorName: "red"),
            Player(name: "Player 5", currentNode: 0, colorName: "blue"),
            Player(name: "Player 6", currentNode: 0, colorName: "purple")
        ]
        let resolvedBoardNodes = boardNodes ?? BoardLayout.detroitPreviewNodes()
        let defaultDestination = resolvedBoardNodes.last?.id ?? 0
        let resolvedDestinationNodeID = destinationNodeID ?? defaultDestination

        initialPlayers = resolvedPlayers
        initialBoardNodes = resolvedBoardNodes
        initialDestinationNodeID = resolvedDestinationNodeID

        self.players = resolvedPlayers
        self.boardNodes = resolvedBoardNodes
        self.destinationNodeID = resolvedDestinationNodeID
        currentPlayerIndex = 0
        gamePhase = .spin
        lastSpinValue = nil
        statusMessage = "Spin to move through Detroit."
    }

    var currentPlayer: Player {
        players[currentPlayerIndex]
    }

    var canSpin: Bool {
        gamePhase == .spin
    }

    func spin() {
        guard canSpin else { return }

        let rolledValue = Int.random(in: 1 ... 6)
        startMove(steps: rolledValue, status: "\(currentPlayer.name) spun a \(rolledValue).")
    }

    func debugMove(steps: Int) {
        guard canSpin else { return }
        guard (1 ... 6).contains(steps) else { return }

        startMove(steps: steps, status: "\(currentPlayer.name) moved \(steps) spaces in preview.")
    }

    func resetGame() {
        players = initialPlayers
        boardNodes = initialBoardNodes
        destinationNodeID = initialDestinationNodeID
        currentPlayerIndex = 0
        gamePhase = .spin
        lastSpinValue = nil
        statusMessage = "Game reset. \(currentPlayer.name)'s turn."
    }

    private func startMove(steps: Int, status: String) {
        lastSpinValue = steps
        statusMessage = status

        Task {
            await moveCurrentPlayer(steps: steps)
        }
    }

    private func moveCurrentPlayer(steps: Int) async {
        guard steps > 0 else { return }

        gamePhase = .moving

        for _ in 0 ..< steps {
            guard let nextNodeID = nextNodeID(for: currentPlayer) else { break }
            players[currentPlayerIndex].currentNode = nextNodeID
            try? await Task.sleep(for: .milliseconds(350))
        }

        resolveLanding()
        try? await Task.sleep(for: .milliseconds(900))
        advanceTurn()
    }

    private func nextNodeID(for player: Player) -> Int? {
        guard let node = boardNode(id: player.currentNode) else { return nil }

        let forwardConnections = node.connections
            .filter { $0 > player.currentNode }
            .sorted()

        return forwardConnections.first ?? node.connections.sorted().first
    }

    private func resolveLanding() {
        let landedNodeID = currentPlayer.currentNode
        guard let node = boardNode(id: landedNodeID) else { return }

        gamePhase = .event

        switch node.type {
        case .free:
            statusMessage = "\(currentPlayer.name) landed on a free space."
        case .moneyGain:
            players[currentPlayerIndex].money += 10
            statusMessage = "\(currentPlayer.name) earned $10."
        case .moneyLoss:
            players[currentPlayerIndex].money = max(0, players[currentPlayerIndex].money - 5)
            statusMessage = "\(currentPlayer.name) lost $5."
        case .chance:
            statusMessage = "\(currentPlayer.name) hit a chance space."
        case .miniGame:
            statusMessage = "Mini-game space reached."
        case .blackHole:
            statusMessage = "\(currentPlayer.name) found a black hole."
        case .busRoute:
            statusMessage = "DDOT shortcut space reached."
        case .peopleMover:
            statusMessage = "People Mover station reached."
        }

        if landedNodeID == destinationNodeID {
            statusMessage = destinationReachedMessage(for: currentPlayer)
        }
    }

    private func destinationReachedMessage(for player: Player) -> String {
        if player.money >= 35 {
            return "\(player.name) reached the Spirit of Detroit and can buy a star next."
        }

        return "\(player.name) reached the Spirit of Detroit but needs $35 for a star."
    }

    private func advanceTurn() {
        guard gamePhase != .gameOver else { return }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.count
        gamePhase = .spin
        statusMessage = "\(currentPlayer.name)'s turn. Spin to move."
    }

    private func boardNode(id: Int) -> BoardNode? {
        boardNodes.first(where: { $0.id == id })
    }
}

