import SwiftUI

// MARK: - Board HUD
struct BoardHUD: View {
    @ObservedObject var gameState: GameState
    var scene: BoardScene?
    var onRoll: ((Int, @escaping () -> Void) -> Void)?
    @State private var showStore: Bool = false
    @State private var rolling: Bool = false
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            Spacer()
            
            HStack(alignment: .bottom, spacing: RCSpacing.md) {
                Spacer()
                
                if !gameState.message.isEmpty {
                    MessageBanner(message: gameState.message)
                }
                
                ControlPod(
                    gameState: gameState,
                    rolling: $rolling,
                    scene: scene,
                    onRoll: onRoll,
                    onStore: { showStore = true }
                )
            }
            .padding(.bottom, RCSpacing.md)
            .padding(.trailing, RCSpacing.md)
        }
        .fullScreenCover(isPresented: $showStore) {
            CornerStoreView(gameState: gameState)
        }
    }
}

// MARK: - Control Pod
struct ControlPod: View {
    @ObservedObject var gameState: GameState
    @Binding var rolling: Bool
    var scene: BoardScene?
    var onRoll: ((Int, @escaping () -> Void) -> Void)?
    var onStore: () -> Void
    @FocusState private var rollFocused: Bool
    
    var playerColor: Color {
        Color.playerColor(for: gameState.currentPlayerIndex)
    }
    
    var buttonActive: Bool {
        gameState.phase == .rolling && !rolling
    }
    
    var buttonLabel: String {
        switch gameState.phase {
        case .rolling: return rolling ? "..." : "ROLL"
        case .moving:  return "MOVING"
        default:       return "WAIT"
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            
            Text("ROUND \(gameState.currentRound)/\(gameState.totalRounds)")
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(.rcSteel)
            
            Text(gameState.currentPlayer.name.uppercased())
                .font(.system(size: 20, weight: .black, design: .monospaced))
                .foregroundColor(playerColor)
                .lineLimit(1)
            
            HStack(spacing: 8) {
                Text("\(gameState.currentPlayer.score) pts")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(.rcChrome)
                
                if gameState.currentPlayer.spiritAwards > 0 {
                    Text("⭐ x\(gameState.currentPlayer.spiritAwards)")
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(.rcGoldStripe)
                }
            }
            
            if !gameState.currentPlayer.items.isEmpty {
                HStack(spacing: 6) {
                    ForEach(gameState.currentPlayer.items, id: \.self) { item in
                        Text(itemEmoji(item))
                            .font(.system(size: 20))
                            .frame(width: 36, height: 36)
                            .background(Color.rcAsphalt)
                            .cornerRadius(6)
                    }
                }
            }
            
            Rectangle()
                .fill(Color.rcSteel.opacity(0.3))
                .frame(height: 1)
            
            Text(rolling ? "..." : (gameState.lastRoll == 0 ? "—" : "\(gameState.lastRoll)"))
                .font(.system(size: 40, weight: .black, design: .monospaced))
                .foregroundColor(.rcGoldStripe)
                .frame(height: 50)
            
            Button(action: handleRoll) {
                HStack(spacing: 8) {
                    Text("🎲")
                        .font(.system(size: 24))
                    Text(buttonLabel)
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(buttonActive ? .rcAsphalt : .rcSteel)
                }
                .frame(width: 180, height: 56)
                .background(buttonActive ? playerColor : Color.rcMidnight)
                .cornerRadius(RCRadius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: RCRadius.md)
                        .stroke(
                            buttonActive ? playerColor : Color.rcSteel.opacity(0.3),
                            lineWidth: 2
                        )
                )
                .scaleEffect(rollFocused ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 0.15), value: rollFocused)
            }
            .buttonStyle(.plain)
            .focused($rollFocused)
            .disabled(!buttonActive)
            
            if gameState.isCornerStoreOpen {
                Button(action: onStore) {
                    HStack(spacing: 6) {
                        Text("🏪")
                            .font(.system(size: 18))
                        Text("STORE")
                            .font(.system(size: 16, weight: .black, design: .monospaced))
                            .foregroundColor(.rcAsphalt)
                    }
                    .frame(width: 180, height: 44)
                    .background(Color.rcGoldStripe)
                    .cornerRadius(RCRadius.sm)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(RCSpacing.md)
        .background(Color.rcMidnight.opacity(0.92))
        .cornerRadius(RCRadius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: RCRadius.lg)
                .stroke(playerColor.opacity(0.6), lineWidth: 2)
        )
        .frame(width: 220)
    }
    
    // MARK: - Handle Roll
    func handleRoll() {
        guard gameState.phase == .rolling else { return }
        guard !rolling else { return }
        rolling = true
        gameState.phase = .moving
        
        let roll = Int.random(in: 1...6)
        
        onRoll?(roll) {
            DispatchQueue.main.async {
                guard let playerIndex = gameState.players.firstIndex(where: {
                    $0.id == gameState.currentPlayer.id
                }) else {
                    rolling = false
                    gameState.phase = .rolling
                    return
                }
                
                let newIndex = gameState.players[playerIndex].spaceIndex + roll
                
                guard let route = gameState.players[playerIndex].route,
                      let routeDef = RouteMap.allRoutes.first(where: {
                          $0.route == route
                      }) else {
                    rolling = false
                    gameState.phase = .rolling
                    return
                }
                
                let spaceIndex = min(newIndex, routeDef.spaces.count - 1)
                gameState.players[playerIndex].spaceIndex = spaceIndex
                gameState.lastRoll = roll
                
                let targetPosition = routeDef.spaces[spaceIndex].position
                let playerSnapshot = gameState.players[playerIndex]
                
                scene?.moveToken(
                    for: playerSnapshot,
                    through: [targetPosition]
                ) {
                    DispatchQueue.main.async {
                        scene?.flashSpace(route: route, index: spaceIndex)
                        rolling = false
                        gameState.handleLanding()
                    }
                }
            }
        }
    }
    
    // MARK: - Item Emoji
    func itemEmoji(_ item: StoreItem) -> String {
        switch item {
        case .cursedTurn:    return "💀"
        case .turnCancel:    return "🚫"
        case .gameOnDemand:  return "🎮"
        case .freeGas:       return "⛽"
        case .blackSuburban: return "🚙"
        }
    }
}

// MARK: - Message Banner
struct MessageBanner: View {
    let message: String
    
    var body: some View {
        Text(message)
            .font(.system(size: 18, weight: .bold, design: .monospaced))
            .foregroundColor(.rcHeadlight)
            .padding(.horizontal, RCSpacing.md)
            .padding(.vertical, RCSpacing.sm)
            .background(Color.rcMidnight.opacity(0.9))
            .cornerRadius(RCRadius.sm)
            .overlay(
                RoundedRectangle(cornerRadius: RCRadius.sm)
                    .stroke(Color.rcSteel.opacity(0.4), lineWidth: 1)
            )
            .frame(maxWidth: 600)
            .lineLimit(2)
            .transition(.opacity)
    }
}

// MARK: - Corner Store View
struct CornerStoreView: View {
    @ObservedObject var gameState: GameState
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.rcAsphalt.ignoresSafeArea()
            
            VStack(spacing: RCSpacing.lg) {
                Text("🏪 CORNER STORE")
                    .font(.system(size: 56, weight: .black, design: .monospaced))
                    .foregroundColor(.rcGoldStripe)
                
                HStack(spacing: RCSpacing.md) {
                    Text("YOUR POINTS: \(gameState.currentPlayer.score)")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(.rcChrome)
                    Text("SPIRIT COST: \(gameState.spiritAwardCost) pts")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(.rcGoldStripe)
                }
                
                LazyVGrid(
                    columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ],
                    spacing: RCSpacing.md
                ) {
                    ForEach(StoreItem.allCases, id: \.self) { item in
                        StoreItemCard(
                            item: item,
                            canAfford: gameState.currentPlayer.score >= item.cost,
                            inventoryFull: gameState.currentPlayer.items.count >= 3,
                            onBuy: { buyItem(item) }
                        )
                    }
                }
                .padding(.horizontal, RCSpacing.xl)
                
                Button("DONE SHOPPING") {
                    gameState.landingState = .none
                    gameState.phase = .rolling
                    dismiss()
                }

                .font(.system(size: 24, weight: .black, design: .monospaced))
                .foregroundColor(.rcAsphalt)
                .frame(width: 300, height: 60)
                .background(Color.rcEngineOrange)
                .cornerRadius(RCRadius.md)
                .buttonStyle(.plain)
            }
        }
    }
    
    func buyItem(_ item: StoreItem) {
        guard gameState.currentPlayer.items.count < 3 else { return }
        guard let index = gameState.players.firstIndex(where: {
            $0.id == gameState.currentPlayer.id
        }) else { return }
        guard gameState.players[index].score >= item.cost else { return }
        gameState.players[index].score -= item.cost
        gameState.players[index].items.append(item)
    }
}


// MARK: - Store Item Card
struct StoreItemCard: View {
    let item: StoreItem
    let canAfford: Bool
    let inventoryFull: Bool
    let onBuy: () -> Void
    @FocusState private var isFocused: Bool
    
    var available: Bool { canAfford && !inventoryFull }
    
    var body: some View {
        Button(action: onBuy) {
            VStack(spacing: RCSpacing.sm) {
                Text(itemEmoji(item))
                    .font(.system(size: 48))
                Text(item.rawValue.uppercased())
                    .font(.system(size: 18, weight: .black, design: .monospaced))
                    .foregroundColor(.rcHeadlight)
                    .multilineTextAlignment(.center)
                Text(item.description)
                    .font(.system(size: 14))
                    .foregroundColor(.rcSteel)
                    .multilineTextAlignment(.center)
                Text("\(item.cost) pts")
                    .font(.system(size: 22, weight: .black, design: .monospaced))
                    .foregroundColor(canAfford ? .rcGoldStripe : .rcRacingRed)
                if inventoryFull {
                    Text("INVENTORY FULL")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.rcRacingRed)
                }
            }
            .padding(RCSpacing.md)
            .background(Color.rcMidnight)
            .cornerRadius(RCRadius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: RCRadius.lg)
                    .stroke(
                        isFocused ? Color.rcEngineOrange : Color.rcSteel.opacity(0.3),
                        lineWidth: isFocused ? 3 : 1
                    )
            )
            .scaleEffect(isFocused ? 1.04 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isFocused)
            .opacity(available ? 1.0 : 0.5)
        }
        .buttonStyle(.plain)
        .focused($isFocused)
        .disabled(!available)
    }
    
    func itemEmoji(_ item: StoreItem) -> String {
        switch item {
        case .cursedTurn:    return "💀"
        case .turnCancel:    return "🚫"
        case .gameOnDemand:  return "🎮"
        case .freeGas:       return "⛽"
        case .blackSuburban: return "🚙"
        }
    }
}
