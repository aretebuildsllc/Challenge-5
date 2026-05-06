import SwiftUI

struct SpaceLandingView: View {
    @ObservedObject var gameState: GameState
    var scene: BoardScene?
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Color.clear
                .ignoresSafeArea()
                .allowsHitTesting(false)
            
            Group {
                switch gameState.landingState {
                case .chanceCard(let card):
                    ChanceCardOverlay(
                        card: card,
                        onDismiss: { gameState.dismissLanding() }
                    )
                case .crossingPoint(let current, let crossing):
                    CrossingPrompt(
                        currentRoute: current,
                        crossingRoute: crossing,
                        onStay: { gameState.stayOnRoute() },
                        onSwitch: { gameState.switchRoute(to: crossing) }
                    )
                case .busRoute(let stops):
                    BusRoutePicker(
                        stops: stops,
                        onSelect: { stop in gameState.takeBus(to: stop) },
                        onCancel: { gameState.dismissLanding() }
                    )
                case .spiritAward(let cost):
                    SpiritAwardPrompt(
                        cost: cost,
                        playerScore: gameState.currentPlayer.score,
                        onBuy: { gameState.purchaseSpiritAward() },
                        onPass: { gameState.dismissLanding() }
                    )
                case .itemUse(let items):
                    ItemUsePrompt(
                        items: items,
                        onUse: { item in gameState.useItem(item) },
                        onSkip: { gameState.dismissLanding() }
                    )
                case .none:
                    EmptyView()
                }
            }
            .padding(.leading, RCSpacing.lg)
            .padding(.bottom, 180)
        }
    }
}

// MARK: - Landing Card Container
struct LandingCard<Content: View>: View {
    let accentColor: Color
    let content: Content
    
    init(accentColor: Color, @ViewBuilder content: () -> Content) {
        self.accentColor = accentColor
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: RCSpacing.sm) {
            content
        }
        .padding(RCSpacing.md)
        .background(Color.rcMidnight.opacity(0.95))
        .cornerRadius(RCRadius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: RCRadius.lg)
                .stroke(accentColor, lineWidth: 3)
        )
        .frame(maxWidth: 520)
        .shadow(color: .black.opacity(0.5), radius: 16)
    }
}

// MARK: - Chance Card
struct ChanceCardOverlay: View {
    let card: ChanceCard
    let onDismiss: () -> Void
    @FocusState private var focused: Bool
    
    var body: some View {
        LandingCard(accentColor: .rcGoldStripe) {
            HStack(spacing: RCSpacing.sm) {
                Text("🍀")
                    .font(.system(size: 40))
                Text("CHANCE")
                    .font(.system(size: 24, weight: .black, design: .monospaced))
                    .foregroundColor(.rcGoldStripe)
            }
            Text(card.description)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.rcHeadlight)
                .fixedSize(horizontal: false, vertical: true)
            Button("GOT IT") { onDismiss() }
                .font(.system(size: 22, weight: .black, design: .monospaced))
                .foregroundColor(.rcAsphalt)
                .padding(.horizontal, RCSpacing.md)
                .padding(.vertical, RCSpacing.xs)
                .background(Color.rcEngineOrange)
                .cornerRadius(RCRadius.sm)
                .buttonStyle(.plain)
                .focused($focused)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focused = true
            }
        }
    }
}

// MARK: - Crossing Prompt
struct CrossingPrompt: View {
    let currentRoute: Route
    let crossingRoute: Route
    let onStay: () -> Void
    let onSwitch: () -> Void
    
    enum CrossingChoice { case stay, switchRoute }
    @FocusState private var focusedButton: CrossingChoice?
    
    var body: some View {
        LandingCard(accentColor: .rcEngineOrange) {
            Text("CROSSING POINT")
                .font(.system(size: 22, weight: .black, design: .monospaced))
                .foregroundColor(.rcEngineOrange)
            Text("Stay or switch routes?")
                .font(.system(size: 18))
                .foregroundColor(.rcChrome)
            HStack(spacing: RCSpacing.sm) {
                Button(action: onStay) {
                    VStack(spacing: 4) {
                        Text("STAY")
                            .font(.system(size: 20, weight: .black, design: .monospaced))
                            .foregroundColor(.rcHeadlight)
                        Text(currentRoute.rawValue)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundColor(.rcSteel)
                    }
                    .frame(width: 200, height: 70)
                    .background(focusedButton == .stay ? Color.rcSteel : Color.rcAsphalt)
                    .cornerRadius(RCRadius.sm)
                    .overlay(
                        RoundedRectangle(cornerRadius: RCRadius.sm)
                            .stroke(
                                focusedButton == .stay ? Color.rcHeadlight : Color.rcSteel,
                                lineWidth: 2
                            )
                    )
                }
                .buttonStyle(.plain)
                .focused($focusedButton, equals: .stay)
                
                Button(action: onSwitch) {
                    VStack(spacing: 4) {
                        Text("SWITCH")
                            .font(.system(size: 20, weight: .black, design: .monospaced))
                            .foregroundColor(focusedButton == .switchRoute ? .rcAsphalt : .rcHeadlight)
                        Text(crossingRoute.rawValue)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundColor(focusedButton == .switchRoute ? .rcAsphalt.opacity(0.7) : .rcSteel)
                    }
                    .frame(width: 200, height: 70)
                    .background(focusedButton == .switchRoute ? Color.rcEngineOrange : Color.rcAsphalt)
                    .cornerRadius(RCRadius.sm)
                    .overlay(
                        RoundedRectangle(cornerRadius: RCRadius.sm)
                            .stroke(Color.rcEngineOrange, lineWidth: 2)
                    )
                }
                .buttonStyle(.plain)
                .focused($focusedButton, equals: .switchRoute)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focusedButton = .stay
            }
        }
    }
}

// MARK: - Bus Route Picker
struct BusRoutePicker: View {
    let stops: [BusStop]
    let onSelect: (BusStop) -> Void
    let onCancel: () -> Void
    @FocusState private var focusedStop: UUID?
    
    var body: some View {
        LandingCard(accentColor: .purple) {
            Text("🚌 BUS ROUTE")
                .font(.system(size: 22, weight: .black, design: .monospaced))
                .foregroundColor(.rcHeadlight)
            Text("Choose your stop")
                .font(.system(size: 16))
                .foregroundColor(.rcSteel)
            VStack(spacing: 6) {
                ForEach(stops) { stop in
                    Button(action: { onSelect(stop) }) {
                        HStack {
                            Text(stop.displayName)
                                .font(.system(size: 18, weight: .bold, design: .monospaced))
                                .foregroundColor(.rcHeadlight)
                            Spacer()
                            Image(systemName: "arrow.right")
                                .foregroundColor(.rcEngineOrange)
                        }
                        .padding(RCSpacing.sm)
                        .background(
                            focusedStop == stop.id
                            ? Color.rcEngineOrange.opacity(0.3)
                            : Color.rcAsphalt
                        )
                        .cornerRadius(RCRadius.sm)
                        .overlay(
                            RoundedRectangle(cornerRadius: RCRadius.sm)
                                .stroke(
                                    focusedStop == stop.id
                                    ? Color.rcEngineOrange
                                    : Color.rcSteel.opacity(0.4),
                                    lineWidth: focusedStop == stop.id ? 2 : 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .focused($focusedStop, equals: stop.id)
                }
            }
            Button("CANCEL") { onCancel() }
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundColor(.rcSteel)
                .buttonStyle(.plain)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focusedStop = stops.first?.id
            }
        }
    }
}

// MARK: - Spirit Award Prompt
struct SpiritAwardPrompt: View {
    let cost: Int
    let playerScore: Int
    let onBuy: () -> Void
    let onPass: () -> Void
    
    enum SpiritChoice { case buy, pass }
    @FocusState private var focusedButton: SpiritChoice?
    
    var canAfford: Bool { playerScore >= cost }
    
    var body: some View {
        LandingCard(accentColor: .rcGoldStripe) {
            HStack(spacing: RCSpacing.sm) {
                Text("⭐")
                    .font(.system(size: 40))
                VStack(alignment: .leading, spacing: 4) {
                    Text("SPIRIT OF DETROIT")
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(.rcGoldStripe)
                    Text("Cost: \(cost) pts  |  You have: \(playerScore) pts")
                        .font(.system(size: 16, design: .monospaced))
                        .foregroundColor(canAfford ? .rcChrome : .rcRacingRed)
                }
            }
            HStack(spacing: RCSpacing.sm) {
                if canAfford {
                    Button("BUY IT") { onBuy() }
                        .font(.system(size: 22, weight: .black, design: .monospaced))
                        .foregroundColor(focusedButton == .buy ? .rcAsphalt : .rcGoldStripe)
                        .padding(.horizontal, RCSpacing.md)
                        .padding(.vertical, RCSpacing.xs)
                        .background(focusedButton == .buy ? Color.rcGoldStripe : Color.rcAsphalt)
                        .cornerRadius(RCRadius.sm)
                        .overlay(
                            RoundedRectangle(cornerRadius: RCRadius.sm)
                                .stroke(Color.rcGoldStripe, lineWidth: 2)
                        )
                        .buttonStyle(.plain)
                        .focused($focusedButton, equals: .buy)
                }
                Button(canAfford ? "PASS" : "KEEP MOVING") { onPass() }
                    .font(.system(size: 22, weight: .black, design: .monospaced))
                    .foregroundColor(.rcHeadlight)
                    .padding(.horizontal, RCSpacing.md)
                    .padding(.vertical, RCSpacing.xs)
                    .background(focusedButton == .pass ? Color.rcSteel : Color.rcAsphalt)
                    .cornerRadius(RCRadius.sm)
                    .overlay(
                        RoundedRectangle(cornerRadius: RCRadius.sm)
                            .stroke(Color.rcSteel, lineWidth: 1)
                    )
                    .buttonStyle(.plain)
                    .focused($focusedButton, equals: .pass)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focusedButton = canAfford ? .buy : .pass
            }
        }
    }
}

// MARK: - Item Use Prompt
struct ItemUsePrompt: View {
    let items: [StoreItem]
    let onUse: (StoreItem) -> Void
    let onSkip: () -> Void
    @FocusState private var focusedItem: StoreItem?
    
    var body: some View {
        LandingCard(accentColor: .rcEngineOrange) {
            Text("USE AN ITEM?")
                .font(.system(size: 22, weight: .black, design: .monospaced))
                .foregroundColor(.rcEngineOrange)
            HStack(spacing: RCSpacing.sm) {
                ForEach(items, id: \.self) { item in
                    Button(action: { onUse(item) }) {
                        VStack(spacing: 4) {
                            Text(itemEmoji(item))
                                .font(.system(size: 32))
                            Text(item.rawValue.uppercased())
                                .font(.system(size: 12, weight: .black, design: .monospaced))
                                .foregroundColor(.rcHeadlight)
                                .multilineTextAlignment(.center)
                        }
                        .frame(width: 100, height: 90)
                        .background(
                            focusedItem == item
                            ? Color.rcEngineOrange.opacity(0.3)
                            : Color.rcAsphalt
                        )
                        .cornerRadius(RCRadius.sm)
                        .overlay(
                            RoundedRectangle(cornerRadius: RCRadius.sm)
                                .stroke(
                                    focusedItem == item
                                    ? Color.rcEngineOrange
                                    : Color.rcGoldStripe,
                                    lineWidth: focusedItem == item ? 3 : 2
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .focused($focusedItem, equals: item)
                }
            }
            Button("SKIP") { onSkip() }
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundColor(.rcSteel)
                .buttonStyle(.plain)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focusedItem = items.first
            }
        }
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

// MARK: - Landing State
enum LandingState: Equatable {
    case none
    case chanceCard(ChanceCard)
    case crossingPoint(Route, Route)
    case busRoute([BusStop])
    case spiritAward(Int)
    case itemUse([StoreItem])
    
    static func == (lhs: LandingState, rhs: LandingState) -> Bool {
        switch (lhs, rhs) {
        case (.none, .none):                             return true
        case (.spiritAward(let a), .spiritAward(let b)): return a == b
        case (.busRoute, .busRoute):                     return true
        case (.chanceCard, .chanceCard):                 return true
        case (.crossingPoint, .crossingPoint):           return true
        case (.itemUse, .itemUse):                       return true
        default:                                         return false
        }
    }
}

// MARK: - Bus Stop
struct BusStop: Identifiable {
    let id: UUID = UUID()
    let route: Route
    let spaceIndex: Int
    let landmark: Landmark?
    
    var displayName: String {
        if let landmark = landmark {
            return "\(route.rawValue) — \(landmark.rawValue)"
        }
        return "\(route.rawValue) — Space \(spaceIndex + 1)"
    }
}
