import SwiftUI

struct PlayerSetupView: View {
    
    @StateObject private var gameState = GameState()
    @State private var playerNames: [String] = ["", "", "", "", "", ""]
    @State private var playerCount: Int = 2
    @State private var gameStarted: Bool = false
    @FocusState private var focusedField: Int?
    
    var activePlayers: [String] {
        Array(playerNames.prefix(playerCount))
    }
    
    var canStart: Bool {
        activePlayers.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }
    
    var body: some View {
        ZStack {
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
            
            VStack(spacing: RCSpacing.lg) {
                
                // MARK: - Title
                VStack(spacing: RCSpacing.xs) {
                    Text("RYVER CITY")
                        .font(.system(size: 72, weight: .black, design: .monospaced))
                        .foregroundColor(.rcGoldStripe)
                    Text("WHO'S PLAYING?")
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundColor(.rcSteel)
                        .kerning(6)
                }
                
                // MARK: - Player Count
                HStack(spacing: RCSpacing.md) {
                    Text("PLAYERS:")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(.rcSteel)
                    
                    HStack(spacing: RCSpacing.sm) {
                        ForEach(2...6, id: \.self) { count in
                            Button("\(count)") {
                                playerCount = count
                            }
                            .font(.system(size: 28, weight: .black, design: .monospaced))
                            .foregroundColor(playerCount == count ? .rcAsphalt : .rcChrome)
                            .frame(width: 60, height: 60)
                            .background(playerCount == count ? Color.rcEngineOrange : Color.rcMidnight)
                            .cornerRadius(RCRadius.sm)
                            .overlay(
                                RoundedRectangle(cornerRadius: RCRadius.sm)
                                    .stroke(Color.rcGoldStripe, lineWidth: playerCount == count ? 0 : 1)
                            )
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                // MARK: - Name Entry
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    spacing: RCSpacing.md
                ) {
                    ForEach(0..<playerCount, id: \.self) { index in
                        PlayerNameField(
                            index: index,
                            name: $playerNames[index],
                            isFocused: focusedField == index,
                            onFocus: { focusedField = index }
                        )
                    }
                }
                .padding(.horizontal, RCSpacing.xl)
                
                // MARK: - Start Button
                Button(action: startGame) {
                    Text("START ENGINE")
                        .font(.system(size: 36, weight: .black, design: .monospaced))
                        .foregroundColor(canStart ? .rcAsphalt : .rcSteel)
                        .frame(width: 400, height: 80)
                        .background(canStart ? Color.rcEngineOrange : Color.rcMidnight)
                        .cornerRadius(RCRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: RCRadius.md)
                                .stroke(Color.rcGoldStripe, lineWidth: canStart ? 0 : 1)
                        )
                }
                .buttonStyle(.plain)
                .disabled(!canStart)
            }
        }
        .fullScreenCover(isPresented: $gameStarted) {
            BoardView(gameState: gameState)
        }

    }
    
    func startGame() {
        let names = activePlayers.map {
            $0.trimmingCharacters(in: .whitespaces)
        }
        gameState.setupGame(playerNames: names)
        gameStarted = true
    }
}

// MARK: - Player Name Field
struct PlayerNameField: View {
    let index: Int
    @Binding var name: String
    let isFocused: Bool
    let onFocus: () -> Void
    
    let playerColors: [Color] = [
        .rcEngineOrange,
        .rcRacingRed,
        .blue,
        .green,
        .purple,
        .yellow
    ]
    
    var playerColor: Color {
        playerColors[index % playerColors.count]
    }
    
    var body: some View {
        HStack(spacing: RCSpacing.sm) {
            // Player number badge
            ZStack {
                Circle()
                    .fill(playerColor)
                    .frame(width: 52, height: 52)
                Text("\(index + 1)")
                    .font(.system(size: 24, weight: .black, design: .monospaced))
                    .foregroundColor(.rcAsphalt)
            }
            
            // Name input
            TextField("Player \(index + 1)", text: $name)
                .font(.system(size: 28, weight: .bold, design: .monospaced))
                .foregroundColor(.rcHeadlight)
                .padding(RCSpacing.sm)
                .background(Color.rcMidnight)
                .cornerRadius(RCRadius.sm)
                .overlay(
                    RoundedRectangle(cornerRadius: RCRadius.sm)
                        .stroke(isFocused ? playerColor : Color.rcSteel.opacity(0.4), lineWidth: 2)
                )
        }
        .padding(RCSpacing.sm)
        .background(Color.rcMidnight.opacity(0.5))
        .cornerRadius(RCRadius.md)
        .overlay(
            RoundedRectangle(cornerRadius: RCRadius.md)
                .stroke(isFocused ? playerColor : Color.clear, lineWidth: 1)
        )
        .onTapGesture { onFocus() }
    }
}
