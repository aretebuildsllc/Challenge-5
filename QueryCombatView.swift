import SwiftUI

struct QueryCombatView: View {
    
    var onComplete: ((Int) -> Void)? = nil
    @StateObject private var vm: QueryCombatViewModel
    
    init(onComplete: ((Int) -> Void)? = nil) {
        self.onComplete = onComplete
        _vm = StateObject(wrappedValue: QueryCombatViewModel())
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.rcAsphalt.ignoresSafeArea()
            
            // Racing stripe accent
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.rcEngineOrange)
                    .frame(height: 6)
                Spacer()
            }
            .ignoresSafeArea()
            
            if vm.gameOver {
                GameOverView(score: vm.score, onDismiss: {
                    onComplete?(vm.score)
                })
            }
                else {
                    
                VStack(spacing: RCSpacing.md) {
                    
                    // MARK: - Header
                    HStack {
                        // Round indicator
                        Text("ROUND \(vm.currentRound)/\(vm.totalRounds)")
                            .font(.system(size: 28, weight: .black, design: .monospaced))
                            .foregroundColor(.rcGoldStripe)
                            .padding(.horizontal, RCSpacing.sm)
                            .padding(.vertical, RCSpacing.xs)
                            .background(Color.rcMidnight)
                            .cornerRadius(RCRadius.sm)
                        
                        Spacer()
                        
                        // Timer
                        TimerView(timeRemaining: vm.timer.timeRemaining)
                        
                        Spacer()
                        
                        // Score
                        VStack(alignment: .trailing) {
                            Text("SCORE")
                                .font(.system(size: 20, weight: .bold, design: .monospaced))
                                .foregroundColor(.rcSteel)
                            Text("\(vm.score)")
                                .font(.system(size: 36, weight: .black, design: .monospaced))
                                .foregroundColor(.rcChrome)
                        }
                    }
                    .padding(.horizontal, RCSpacing.lg)
                    .padding(.top, RCSpacing.md)
                    
                    Spacer()
                    
                    // MARK: - Question
                    Text(vm.currentQuestion.text)
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.rcHeadlight)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, RCSpacing.xl)
                    
                    Spacer()
                    
                    // MARK: - Answer Grid
                    LazyVGrid(columns: columns, spacing: RCSpacing.md) {
                        ForEach(vm.currentQuestion.options, id: \.self) { option in
                            AnswerButton(
                                text: option,
                                state: buttonState(for: option),
                                action: { vm.selectAnswer(option) }
                            )
                        }
                    }
                    .padding(.horizontal, RCSpacing.lg)
                    .padding(.bottom, RCSpacing.lg)
                }
            }
        }
        .onAppear {
            vm.startGame()
        }
    }
    
    // MARK: - Layout
    private var columns: [GridItem] {
        [
            GridItem(.flexible(), spacing: RCSpacing.md),
            GridItem(.flexible(), spacing: RCSpacing.md)
        ]
    }
    
    // MARK: - Button State Logic
    func buttonState(for option: String) -> AnswerButtonState {
        guard let selected = vm.selectedAnswer else { return .idle }
        if option == vm.currentQuestion.correctAnswer { return .correct }
        if option == selected { return .wrong }
        return .dimmed
    }
}

// MARK: - Answer Button State
enum AnswerButtonState {
    case idle, correct, wrong, dimmed
}

// MARK: - Answer Button
struct AnswerButton: View {
    let text: String
    let state: AnswerButtonState
    let action: () -> Void
    
    var backgroundColor: Color {
        switch state {
        case .idle: return Color.rcMidnight
        case .correct: return Color.rcEngineOrange
        case .wrong: return Color.rcRacingRed
        case .dimmed: return Color.rcMidnight.opacity(0.4)
        }
    }
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(state == .dimmed ? .rcSteel : .rcHeadlight)
                .frame(maxWidth: .infinity)
                .padding(RCSpacing.md)
                .background(backgroundColor)
                .cornerRadius(RCRadius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: RCRadius.md)
                        .stroke(Color.rcGoldStripe, lineWidth: state == .idle ? 1 : 0)
                )
        }
        .disabled(vm_disabled)
    }
    
    var vm_disabled: Bool {
        state == .correct || state == .wrong || state == .dimmed
    }
}

// MARK: - Timer View
struct TimerView: View {
    let timeRemaining: Int
    
    var timerColor: Color {
        switch timeRemaining {
        case 30...60: return .rcEngineOrange
        case 10..<30: return .rcGoldStripe
        default: return .rcRacingRed
        }
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text("TIME")
                .font(.system(size: 20, weight: .bold, design: .monospaced))
                .foregroundColor(.rcSteel)
            Text("\(timeRemaining)")
                .font(.system(size: 52, weight: .black, design: .monospaced))
                .foregroundColor(timerColor)
        }
    }
}

// MARK: - Game Over View
struct GameOverView: View {
    let score: Int
    var onDismiss: (() -> Void)? = nil
    @FocusState private var focused: Bool
    
    var body: some View {
        ZStack {
            Color.rcAsphalt.ignoresSafeArea()
            
            VStack(spacing: RCSpacing.lg) {
                Text("GAME OVER")
                    .font(.system(size: 72, weight: .black, design: .monospaced))
                    .foregroundColor(.rcEngineOrange)
                
                Text("FINAL SCORE")
                    .font(.system(size: 32, weight: .bold, design: .monospaced))
                    .foregroundColor(.rcSteel)
                
                Text("\(score)")
                    .font(.system(size: 96, weight: .black, design: .monospaced))
                    .foregroundColor(.rcGoldStripe)
                
                Text("Points added to your board score!")
                    .font(.system(size: 24, design: .monospaced))
                    .foregroundColor(.rcChrome)
                
                Button("BACK TO BOARD") {
                    onDismiss?()
                }
                .font(.system(size: 28, weight: .black, design: .monospaced))
                .foregroundColor(.rcAsphalt)
                .frame(width: 320, height: 70)
                .background(Color.rcEngineOrange)
                .cornerRadius(RCRadius.md)
                .buttonStyle(.plain)
                .focused($focused)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focused = true
            }
        }
    }
}


