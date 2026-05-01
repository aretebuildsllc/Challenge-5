import SwiftUI
import SpriteKit

struct BoardView: View {
    
    @ObservedObject var gameState: GameState
    @State private var showDiceRoll: Bool = false
    @State private var diceResult: Int = 1
    @State private var pendingRoll: (() -> Void)? = nil
    @State private var boardScene: BoardScene = {
        let s = BoardScene()
        s.size = CGSize(width: 1920, height: 1080)
        s.scaleMode = .aspectFill
        return s
    }()
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            SpriteView(scene: boardScene, options: [.allowsTransparency])
                .ignoresSafeArea()

            
            BoardHUD(
                gameState: gameState,
                scene: boardScene,
                onRoll: { result, completion in
                    diceResult = result
                    pendingRoll = completion
                    showDiceRoll = true
                }
            )
            
            if gameState.showPointsFlash {
                PointsFlashView(points: gameState.lastPointsEarned)
            }
            
            if gameState.phase == .endOfRound {
                EndOfRoundOverlay(gameState: gameState)
            }
            
            if gameState.phase == .gameOver {
                GameOverOverlay(gameState: gameState)
            }
            
            if gameState.phase == .miniGame {
                MiniGameLauncher(
                    gameState: gameState,
                    gameType: .queryCombat
                )
            }
            
            if gameState.phase == .miniGameAlt {
                MiniGameLauncher(
                    gameState: gameState,
                    gameType: .mimicsMystery
                )
            }
            
            if gameState.showSpiritReveal {
                SpiritRevealOverlay(gameState: gameState)
            }
            
            if gameState.landingState != .none {
                SpaceLandingView(
                    gameState: gameState,
                    scene: boardScene
                )
            }
            
            if showDiceRoll {
                DiceRollView(
                    result: diceResult,
                    playerName: gameState.currentPlayer.name,
                    playerColor: Color.playerColor(
                        for: gameState.currentPlayerIndex
                    )
                ) {
                    showDiceRoll = false
                    pendingRoll?()
                    pendingRoll = nil
                }
            }
        }
        .onAppear {
            boardScene.gameState = gameState
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                boardScene.addPlayerTokens(players: gameState.players)
                boardScene.highlightToken(for: gameState.currentPlayer.id)
                boardScene.illuminateRoute(for: gameState.currentPlayer)
                revealSpiritAward()
            }
        }
        .onChange(of: gameState.currentRound) { _ in
            revealSpiritAward()
        }
        .onChange(of: gameState.chanceMoveTrigger) { _ in
            moveCurrentPlayerToken()
        }
        .onChange(of: gameState.currentPlayerIndex) { _ in
            boardScene.highlightToken(for: gameState.currentPlayer.id)
            boardScene.clearRouteIllumination()
            boardScene.illuminateRoute(for: gameState.currentPlayer)
        }
        .onChange(of: gameState.lastRoll) { _ in
            moveCurrentPlayerToken()
        }
    }
    
    func moveCurrentPlayerToken() {
        let player = gameState.currentPlayer
        guard let route = player.route,
              let routeDef = RouteMap.allRoutes.first(where: {
                  $0.route == route
              }) else { return }
        let spaceIndex = min(player.spaceIndex, routeDef.spaces.count - 1)
        let targetPosition = routeDef.spaces[spaceIndex].position
        boardScene.moveToken(for: player, through: [targetPosition]) {
            boardScene.flashSpace(route: route, index: spaceIndex)
        }
    }
    
    func revealSpiritAward() {
        let pool = RouteMap.spiritAwardPool
        let position = pool[gameState.currentRound % pool.count]
        boardScene.revealSpiritAward(at: position)
    }
}

// MARK: - Points Flash View
struct PointsFlashView: View {
    let points: Int
    var body: some View {
        VStack {
            Text(points > 0 ? "+\(points)" : "\(points)")
                .font(.system(size: 96, weight: .black, design: .monospaced))
                .foregroundColor(points > 0 ? .rcEngineOrange : .rcRacingRed)
                .shadow(color: .black.opacity(0.5), radius: 8)
            Spacer()
        }
        .padding(.top, RCSpacing.xl)
        .allowsHitTesting(false)
    }
}

// MARK: - End of Round Overlay
struct EndOfRoundOverlay: View {
    @ObservedObject var gameState: GameState
    var body: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()
            VStack(spacing: RCSpacing.md) {
                Text("ROUND \(gameState.currentRound - 1) COMPLETE")
                    .font(.system(size: 64, weight: .black, design: .monospaced))
                    .foregroundColor(.rcGoldStripe)
                Text("ROUND \(gameState.currentRound) STARTING...")
                    .font(.system(size: 32, weight: .bold, design: .monospaced))
                    .foregroundColor(.rcChrome)
                VStack(spacing: RCSpacing.sm) {
                    ForEach(gameState.players.sorted {
                        $0.spiritAwards != $1.spiritAwards
                        ? $0.spiritAwards > $1.spiritAwards
                        : $0.score > $1.score
                    }) { player in
                        HStack {
                            Text(player.name.uppercased())
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundColor(.rcHeadlight)
                            Spacer()
                            Text("⭐ x\(player.spiritAwards)")
                                .font(.system(size: 20, design: .monospaced))
                                .foregroundColor(.rcGoldStripe)
                            Text("\(player.score) pts")
                                .font(.system(size: 24, weight: .black, design: .monospaced))
                                .foregroundColor(.rcEngineOrange)
                        }
                        .padding(.horizontal, RCSpacing.xl)
                    }
                }
            }
        }
    }
}

// MARK: - Game Over Overlay
struct GameOverOverlay: View {
    @ObservedObject var gameState: GameState
    var body: some View {
        ZStack {
            Color.rcAsphalt.ignoresSafeArea()
            VStack(spacing: RCSpacing.lg) {
                Text("RYVER CITY")
                    .font(.system(size: 48, weight: .black, design: .monospaced))
                    .foregroundColor(.rcEngineOrange)
                Text("GAME OVER")
                    .font(.system(size: 80, weight: .black, design: .monospaced))
                    .foregroundColor(.rcGoldStripe)
                if let winner = gameState.winner {
                    Text("\(winner.name.uppercased()) WINS")
                        .font(.system(size: 56, weight: .black, design: .monospaced))
                        .foregroundColor(.rcHeadlight)
                }
                VStack(spacing: RCSpacing.sm) {
                    ForEach(gameState.players.sorted {
                        if $0.spiritAwards != $1.spiritAwards {
                            return $0.spiritAwards > $1.spiritAwards
                        }
                        return $0.score > $1.score
                    }) { player in
                        HStack {
                            Text(player.name.uppercased())
                                .font(.system(size: 28, weight: .bold, design: .monospaced))
                                .foregroundColor(.rcHeadlight)
                            Spacer()
                            Text("⭐ x\(player.spiritAwards)")
                                .font(.system(size: 24, design: .monospaced))
                                .foregroundColor(.rcGoldStripe)
                            Text("\(player.score) pts")
                                .font(.system(size: 28, weight: .black, design: .monospaced))
                                .foregroundColor(.rcEngineOrange)
                        }
                        .padding(.horizontal, RCSpacing.xl)
                    }
                }
            }
        }
    }
}

// MARK: - Mini Game Type
enum MiniGameType { case queryCombat, mimicsMystery }

// MARK: - Mini Game Launcher
struct MiniGameLauncher: View {
    @ObservedObject var gameState: GameState
    let gameType: MiniGameType
    @State private var showIntro: Bool = true
    @State private var showGame: Bool = false
    
    var gameTitle: String {
        gameType == .queryCombat ? "QUERY COMBAT" : "MIMICS & MYSTERY"
    }
    
    var gameDescription: String {
        gameType == .queryCombat
        ? "10 rounds of Detroit trivia\n2 pts per correct answer"
        : "Team word game\nWinning team earns points"
    }
    
    var redTeam: [Player] {
        Array(gameState.players.prefix(gameState.players.count / 2))
    }
    
    var blueTeam: [Player] {
        Array(gameState.players.suffix(gameState.players.count / 2))
    }
    
    var body: some View {
        ZStack {
            if showIntro {
                MiniGameIntroSheet(
                    playerName: gameState.currentPlayer.name,
                    gameTitle: gameTitle,
                    gameDescription: gameDescription,
                    onStart: {
                        showIntro = false
                        showGame = true
                    },
                    onSkip: {
                        gameState.phase = .rolling
                        gameState.advanceTurn()
                    }
                )
            } else if showGame {
                if gameType == .queryCombat {
                    QueryCombatView(onComplete: { score in
                        awardPoints(score)
                    })
                } else {
                    MimicsMysteryView(
                        redTeam: redTeam,
                        blueTeam: blueTeam,
                        onComplete: { winningScore in
                            awardTeamPoints(winningScore)
                        }
                    )
                }
            }
        }
    }
    
    func awardPoints(_ score: Int) {
        if let index = gameState.players.firstIndex(where: {
            $0.id == gameState.currentPlayer.id
        }) {
            gameState.players[index].score += score
            gameState.message = "\(gameState.players[index].name) earned \(score) pts!"
        }
        gameState.phase = .rolling
        gameState.advanceTurn()
    }
    
    func awardTeamPoints(_ score: Int) {
        for index in gameState.players.indices {
            gameState.players[index].score += score
        }
        gameState.message = "Winning team earned \(score) pts each!"
        gameState.phase = .rolling
        gameState.advanceTurn()
    }
}

// MARK: - Mini Game Intro Sheet
struct MiniGameIntroSheet: View {
    let playerName: String
    let gameTitle: String
    let gameDescription: String
    let onStart: () -> Void
    let onSkip: () -> Void
    @FocusState private var focusedButton: IntroChoice?
    
    enum IntroChoice { case start, skip }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()
            VStack(spacing: RCSpacing.lg) {
                Text("🎮")
                    .font(.system(size: 80))
                Text("MINI GAME")
                    .font(.system(size: 64, weight: .black, design: .monospaced))
                    .foregroundColor(.rcEngineOrange)
                Text("\(playerName.uppercased()) LANDED ON A MINI GAME SPACE")
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                    .foregroundColor(.rcHeadlight)
                    .multilineTextAlignment(.center)
                VStack(spacing: RCSpacing.sm) {
                    Text(gameTitle)
                        .font(.system(size: 36, weight: .black, design: .monospaced))
                        .foregroundColor(.rcGoldStripe)
                    Text(gameDescription)
                        .font(.system(size: 22))
                        .foregroundColor(.rcSteel)
                        .multilineTextAlignment(.center)
                }
                .padding(RCSpacing.lg)
                .background(Color.rcMidnight)
                .cornerRadius(RCRadius.lg)
                .overlay(
                    RoundedRectangle(cornerRadius: RCRadius.lg)
                        .stroke(Color.rcGoldStripe, lineWidth: 2)
                )
                HStack(spacing: RCSpacing.lg) {
                    Button("LET'S GO") { onStart() }
                        .font(.system(size: 32, weight: .black, design: .monospaced))
                        .foregroundColor(.rcAsphalt)
                        .frame(width: 260, height: 72)
                        .background(
                            focusedButton == .start
                            ? Color.rcGoldStripe
                            : Color.rcEngineOrange
                        )
                        .cornerRadius(RCRadius.md)
                        .buttonStyle(.plain)
                        .focused($focusedButton, equals: .start)
                    Button("SKIP") { onSkip() }
                        .font(.system(size: 28, weight: .black, design: .monospaced))
                        .foregroundColor(.rcSteel)
                        .frame(width: 180, height: 72)
                        .background(Color.rcMidnight)
                        .cornerRadius(RCRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: RCRadius.md)
                                .stroke(Color.rcSteel, lineWidth: 2)
                        )
                        .buttonStyle(.plain)
                        .focused($focusedButton, equals: .skip)
                }
            }
            .padding(RCSpacing.xl)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focusedButton = .start
            }
        }
    }
}

// MARK: - Spirit Reveal Overlay
struct SpiritRevealOverlay: View {
    @ObservedObject var gameState: GameState
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: RCSpacing.lg) {
                Text("⭐")
                    .font(.system(size: 120))
                Text("SPIRIT OF DETROIT")
                    .font(.system(size: 56, weight: .black, design: .monospaced))
                    .foregroundColor(.rcGoldStripe)
                Text("ROUND \(gameState.currentRound)")
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
                    .foregroundColor(.rcEngineOrange)
                Text("Cost: \(gameState.spiritAwardCost) pts")
                    .font(.system(size: 28, design: .monospaced))
                    .foregroundColor(.rcChrome)
                Text("Find it on the board!")
                    .font(.system(size: 24, design: .monospaced))
                    .foregroundColor(.rcSteel)
            }
        }
    }
}
