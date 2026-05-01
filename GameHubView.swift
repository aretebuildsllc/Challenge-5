import SwiftUI

struct GameHubView: View {
    
    @State private var selectedGame: GameType? = nil
    
    var body: some View {
        ZStack {
            // Background
            Color.rcAsphalt.ignoresSafeArea()
            
            // Racing stripes
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.rcEngineOrange)
                    .frame(height: 6)
                Spacer()
                Rectangle()
                    .fill(Color.rcEngineOrange)
                    .frame(height: 6)
            }
            .ignoresSafeArea()
            
            VStack(spacing: RCSpacing.xl) {
                
                // MARK: - Title
                VStack(spacing: RCSpacing.xs) {
                    Text("RYVER CITY")
                        .font(.system(size: 96, weight: .black, design: .monospaced))
                        .foregroundColor(.rcGoldStripe)
                    Text("MOTOR CITY GAME NIGHT")
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundColor(.rcSteel)
                        .kerning(8)
                }
                
                // MARK: - Game Select
                HStack(spacing: RCSpacing.lg) {
                    GameCard(
                        title: "QUERY\nCOMBAT",
                        subtitle: "Detroit Trivia",
                        icon: "🏆",
                        accentColor: .rcEngineOrange,
                        action: { selectedGame = .queryCombat }
                    )
                    
                    GameCard(
                        title: "MIMICS &\nMYSTERY",
                        subtitle: "Word Game",
                        icon: "🎭",
                        accentColor: .rcGoldStripe,
                        action: { selectedGame = .mimicsMystery }
                    )
                }
            }
        }
        .fullScreenCover(item: $selectedGame) { game in
            switch game {
            case .queryCombat:
                QueryCombatView()
            case .mimicsMystery:
                Text("Mimics & Mystery Coming Soon")
                    .foregroundColor(.rcHeadlight)
                    .background(Color.rcAsphalt.ignoresSafeArea())
            }
        }
    }
}

// MARK: - Game Type
enum GameType: String, Identifiable {
    case queryCombat
    case mimicsMystery
    var id: String { rawValue }
}

// MARK: - Game Card
struct GameCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let accentColor: Color
    let action: () -> Void
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: RCSpacing.md) {
                Text(icon)
                    .font(.system(size: 72))
                
                Text(title)
                    .font(.system(size: 48, weight: .black, design: .monospaced))
                    .foregroundColor(.rcHeadlight)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(.rcSteel)
                
                Rectangle()
                    .fill(accentColor)
                    .frame(height: 4)
                    .padding(.horizontal, RCSpacing.md)
            }
            .padding(RCSpacing.lg)
            .frame(width: 400, height: 400)
            .background(Color.rcMidnight)
            .cornerRadius(RCRadius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: RCRadius.lg)
                    .stroke(isFocused ? accentColor : Color.rcSteel.opacity(0.3), lineWidth: isFocused ? 4 : 1)
            )
            .scaleEffect(isFocused ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
        .focused($isFocused)
        .buttonStyle(.plain)
    }
}
