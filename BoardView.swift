import SpriteKit
import SwiftUI

struct BoardView: View {
    let gameState: GameState
    
    @State private var scene = BoardScene(size: CGSize(width: 1080, height: 720))
    
    var body: some View {
        SpriteView(scene: scene)
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay(
                (RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 2))
                )
            .onAppear {
                syncScene()
            }
            .onChange(of: sceneSignature) { _, _ in
                syncScene()
                }
    }
    
    private var sceneSignature: String {
        let positions = gameState.players.map { "\($0.id.uuidString)-\($0.currentNode)"}
            .joined(separator: "!")
        return "\(gameState.destinationNodeID)-\(positions)"
    }
    
    private func syncScene() {
        scene.render(
            nodes: gameState.boardNodes,
            players: gameState.players,
            destinationNodeID: gameState.destinationNodeID
        )
    }
}
