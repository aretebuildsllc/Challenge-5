import SwiftUI

struct MimicsMysteryView: View {
    
    @StateObject private var vm: MimicsMysteryViewModel
    
    var onComplete: ((Int) -> Void)? = nil
    
    init(redTeam: [Player], blueTeam: [Player], onComplete: ((Int) -> Void)? = nil) {
        self.onComplete = onComplete
        _vm = StateObject(wrappedValue: MimicsMysteryViewModel(
            redTeam: redTeam,
            blueTeam: blueTeam
        ))
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.rcAsphalt.ignoresSafeArea()
            
            // Gold racing stripes
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.rcGoldStripe)
                    .frame(height: 6)
                Spacer()
                Rectangle()
                    .fill(Color.rcGoldStripe)
                    .frame(height: 6)
            }
            .ignoresSafeArea()
            
            if vm.gameOver {
                MimicsGameOverView(
                    redScore: vm.redTeamScore,
                    blueScore: vm.blueTeamScore,
                    winner: vm.winner
                )
            } else {
                VStack(spacing: RCSpacing.md) {
                    
                    // MARK: - Header
                    HStack {
                        // Red Team Score
                        TeamScoreView(
                            teamName: "RED",
                            score: vm.redTeamScore,
                            isActive: vm.activeTeam == .red,
                            color: .rcRacingRed
                        )
                        
                        Spacer()
                        
                        // Timer
                        TimerView(timeRemaining: vm.timer.timeRemaining)
                        
                        Spacer()
                        
                        // Blue Team Score
                        TeamScoreView(
                            teamName: "BLUE",
                            score: vm.blueTeamScore,
                            isActive: vm.activeTeam == .blue,
                            color: .blue
                        )
                    }
                    .padding(.horizontal, RCSpacing.lg)
                    .padding(.top, RCSpacing.md)
                    
                    // MARK: - Round
                    Text("ROUND \(vm.currentRound)/\(vm.totalRounds)")
                        .font(.system(size: 28, weight: .black, design: .monospaced))
                        .foregroundColor(.rcGoldStripe)
                    
                    Spacer()
                    
                    // MARK: - Card
                    VStack(spacing: RCSpacing.lg) {
                        
                        // Active team label
                        Text("\(vm.activeTeam.rawValue.uppercased()) TEAM DESCRIBES")
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(vm.activeTeam == .red ? .rcRacingRed : .blue)
                            .kerning(4)
                        
                        // Word
                        Text(vm.currentCard.word)
                            .font(.system(size: 64, weight: .black))
                            .foregroundColor(.rcHeadlight)
                            .multilineTextAlignment(.center)
                        
                        // Divider
                        Rectangle()
                            .fill(Color.rcGoldStripe)
                            .frame(height: 2)
                            .padding(.horizontal, RCSpacing.xl)
                        
                        // Forbidden words
                        VStack(alignment: .leading, spacing: RCSpacing.xs) {
                            Text("CANNOT SAY OR ACT:")
                                .font(.system(size: 20, weight: .bold, design: .monospaced))
                                .foregroundColor(.rcSteel)
                            
                            ForEach(vm.currentCard.forbidden, id: \.self) { word in
                                HStack(spacing: RCSpacing.xs) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.rcRacingRed)
                                    Text(word)
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.rcChrome)
                                }
                            }
                        }
                        .padding(RCSpacing.md)
                        .background(Color.rcMidnight)
                        .cornerRadius(RCRadius.md)
                        
                        // Result flash
                        if let result = vm.roundResult {
                            Text(result == .correct ? "✅ GOT IT!" : "⏭️ PASSED")
                                .font(.system(size: 48, weight: .black, design: .monospaced))
                                .foregroundColor(result == .correct ? .rcEngineOrange : .rcSteel)
                                .transition(.scale)
                        }
                    }
                    .padding(RCSpacing.lg)
                    .background(Color.rcMidnight)
                    .cornerRadius(RCRadius.lg)
                    .overlay(
                        RoundedRectangle(cornerRadius: RCRadius.lg)
                            .stroke(
                                vm.activeTeam == .red ? Color.rcRacingRed : Color.blue,
                                lineWidth: 3
                            )
                    )
                    .padding(.horizontal, RCSpacing.xl)
                    
                    Spacer()
                    
                    // MARK: - Action Buttons
                    HStack(spacing: RCSpacing.xl) {
                        // Pass
                        Button(action: vm.pass) {
                            Text("PASS")
                                .font(.system(size: 32, weight: .black, design: .monospaced))
                                .foregroundColor(.rcHeadlight)
                                .frame(width: 280, height: 80)
                                .background(Color.rcMidnight)
                                .cornerRadius(RCRadius.md)
                                .overlay(
                                    RoundedRectangle(cornerRadius: RCRadius.md)
                                        .stroke(Color.rcSteel, lineWidth: 2)
                                )
                        }
                        .buttonStyle(.plain)
                        
                        // Got It
                        Button(action: vm.gotIt) {
                            Text("GOT IT")
                                .font(.system(size: 32, weight: .black, design: .monospaced))
                                .foregroundColor(.rcAsphalt)
                                .frame(width: 280, height: 80)
                                .background(Color.rcEngineOrange)
                                .cornerRadius(RCRadius.md)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, RCSpacing.lg)
                }
            }
        }
        .onAppear {
            vm.startGame()
        }
    }
}

// MARK: - Team Score View
struct TeamScoreView: View {
    let teamName: String
    let score: Int
    let isActive: Bool
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(teamName)
                .font(.system(size: 24, weight: .bold, design: .monospaced))
                .foregroundColor(isActive ? color : .rcSteel)
            Text("\(score)")
                .font(.system(size: 52, weight: .black, design: .monospaced))
                .foregroundColor(isActive ? color : .rcSteel)
            if isActive {
                Rectangle()
                    .fill(color)
                    .frame(width: 60, height: 3)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isActive)
    }
}

// MARK: - Game Over View
struct MimicsGameOverView: View {
    let redScore: Int
    let blueScore: Int
    let winner: Team?
    
    var body: some View {
        VStack(spacing: RCSpacing.lg) {
            Text("GAME OVER")
                .font(.system(size: 72, weight: .black, design: .monospaced))
                .foregroundColor(.rcGoldStripe)
            
            HStack(spacing: RCSpacing.xl) {
                VStack {
                    Text("RED")
                        .font(.system(size: 32, weight: .black, design: .monospaced))
                        .foregroundColor(.rcRacingRed)
                    Text("\(redScore)")
                        .font(.system(size: 72, weight: .black, design: .monospaced))
                        .foregroundColor(.rcRacingRed)
                }
                
                Text("VS")
                    .font(.system(size: 48, weight: .black, design: .monospaced))
                    .foregroundColor(.rcSteel)
                
                VStack {
                    Text("BLUE")
                        .font(.system(size: 32, weight: .black, design: .monospaced))
                        .foregroundColor(.blue)
                    Text("\(blueScore)")
                        .font(.system(size: 72, weight: .black, design: .monospaced))
                        .foregroundColor(.blue)
                }
            }
            
            if let winner = winner {
                Text("\(winner.rawValue.uppercased()) TEAM WINS")
                    .font(.system(size: 48, weight: .black, design: .monospaced))
                    .foregroundColor(.rcEngineOrange)
            } else {
                Text("IT'S A TIE")
                    .font(.system(size: 48, weight: .black, design: .monospaced))
                    .foregroundColor(.rcGoldStripe)
            }
        }
    }
}
