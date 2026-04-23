import SwiftUI

struct ContentView: View {
    
    @State private var selectedGame: DemoGame = .queryCombat
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            
            // Game View
            switch selectedGame {
            case .queryCombat:
                QueryCombatView()
            case .mimicsMystery:
                MimicsMysteryView(
                    redTeam: [Player(name: "Ash"), Player(name: "Jordan")],
                    blueTeam: [Player(name: "Marcus"), Player(name: "Taylor")]
                )
            }
            
            // Dev Switcher
            HStack(spacing: 16) {
                ForEach(DemoGame.allCases, id: \.self) { game in
                    Button(game.label) {
                        selectedGame = game
                    }
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(selectedGame == game ? .rcEngineOrange : .rcSteel)
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
            .background(Color.rcMidnight.opacity(0.8))
            .cornerRadius(8)
            .padding(24)
        }
    }
}

// MARK: - Demo Game Enum
enum DemoGame: CaseIterable {
    case queryCombat
    case mimicsMystery
    
    var label: String {
        switch self {
        case .queryCombat: return "Query Combat"
        case .mimicsMystery: return "Mimics & Mystery"
        }
    }
}
