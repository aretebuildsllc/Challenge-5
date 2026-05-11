import SwiftUI

struct ContentView: View {
    @State private var gameState = GameState()

    var body: some View {
        ZStack {
            LinearGradient (
                colors: [
                    Color(red: 0.04, green: 0.08, blue: 0.13),
                    Color(red: 0.09, green: 0.14, blue: 0.24)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 28) {
                header
                BoardView(gameState: gameState)
                    .frame(height: 620)
                
                HStack(alignment: .center, spacing: 24) {
                    playersPanel
                    controlPanel
                }
            }
            .padding(.horizontal, 60)
            .padding(.vertical, 40)
        }
    }
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Ryver City Party")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                
                Text("Reach the Spirit of Detroit, spend $35, and collect 3 stars to win!")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.white.opacity(0.75))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 8) {
                Text("Active Player")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.7))
                
                Text(gameState.currentPlayer.name)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(gameState.currentPlayer.tokenColor)
            }
        }
    }
    
    private var playersPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(gameState.gamePhase.title)
                .font(.headline)
                .foregroundStyle(.white)
            
            Text(gameState.statusMessage)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.8))
                .lineLimit(2)
            
            Text("Spin: \(gameState.lastSpinValue.map(String.init) ?? "-")")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            
            Button {
                gameState.spin()
            } label: {
                Text("Spin")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
            }
            .buttonStyle(FocusActionButtonStyle())
            .disabled(!gameState.canSpin)
            
            previewControls
            
            Text("Destination: Node \(gameState.destinationNodeID)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.yellow)
        }
        .padding(28)
        .frame(width: 360, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        )
    }
    
    private var controlPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Control Panel")
                .font(.headline)
                .foregroundStyle(.white)
        }
        .padding(28)
        .frame(width: 360, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        )
    }
    
    private var previewControls: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preview Controls")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white.opacity(0.75))
            
            HStack(spacing: 12) {
                ForEach([1, 3, 6], id: \.self) { step in
                    Button {
                        gameState.debugMove(steps: step)
                    } label: {
                        Text("+\(step)")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(FocusActionButtonStyle())
                    .disabled(!gameState.canSpin)
                }
            }
            
            Button {
                gameState.resetGame()
            } label: {
                Text("Reset Board")
                    .font(.headline.weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(FocusActionButtonStyle())
            
            Text("Use 'Spin' for the real turn flow, or tap '+1', '+3', '+6' in canvas to force a move. ")
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.62))
        }
     }
  }

#Preview {
    ContentView()
}

