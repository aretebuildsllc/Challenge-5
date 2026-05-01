import Foundation
import Combine

class QueryCombatViewModel: ObservableObject {
    var onGameComplete: ((Int) -> Void)?
    
    // MARK: - Published State
    @Published var currentQuestion: Question
    @Published var selectedAnswer: String? = nil
    @Published var isCorrect: Bool? = nil
    @Published var score: Int = 0
    @Published var currentRound: Int = 1
    @Published var gameOver: Bool = false

    
    // MARK: - Properties
    let totalRounds: Int = 10
    private var questions: [Question]
    let timer: GameTimer
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    init() {
        self.questions = detroitQuestions.shuffled()
        self.currentQuestion = questions[0]
        self.timer = GameTimer(duration: 60)
        setupTimerObserver()
    }
    
    // MARK: - Timer Observer
    private func setupTimerObserver() {
        timer.$isFinished
            .sink { [weak self] finished in
                guard let self = self else { return }
                if finished {
                    self.advanceRound()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Game Actions
    func startGame() {
        timer.start()
    }
    
    func selectAnswer(_ answer: String) {
        guard selectedAnswer == nil else { return }
        selectedAnswer = answer
        isCorrect = answer == currentQuestion.correctAnswer
        if isCorrect == true {
            score += pointsForTimeRemaining()
        }
        timer.stop()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.advanceRound()
        }
    }
    
    func advanceRound() {
        if currentRound >= totalRounds {
            gameOver = true
            onGameComplete?(score)
            return
        }
        currentRound += 1
        currentQuestion = questions[currentRound - 1]
        selectedAnswer = nil
        isCorrect = nil
        timer.reset()
        timer.start()
    }
    
    // MARK: - Scoring
    private func pointsForTimeRemaining() -> Int {
        return 2
    }
}
