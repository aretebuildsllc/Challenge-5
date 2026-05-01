import Foundation
import Combine

class MimicsMysteryViewModel: ObservableObject {
    
    // MARK: - Published State
    @Published var currentCard: MimicsCard
    @Published var redTeamScore: Int = 0
    @Published var blueTeamScore: Int = 0
    @Published var currentRound: Int = 1
    @Published var gameOver: Bool = false
    @Published var activeTeam: Team = .red
    @Published var roundResult: RoundResult? = nil
    
    // MARK: - Properties
    let totalRounds: Int = 10
    private var cards: [MimicsCard]
    let timer: GameTimer
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    init(redTeam: [Player], blueTeam: [Player]) {
        self.cards = mimicsCards.shuffled()
        self.currentCard = cards[0]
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
    
    func gotIt() {
        timer.stop()
        if activeTeam == .red {
            redTeamScore += 2
        } else {
            blueTeamScore += 2
        }
        roundResult = .correct
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.advanceRound()
        }
    }
    
    func pass() {
        timer.stop()
        roundResult = .passed
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.advanceRound()
        }
    }
    
    func advanceRound() {
        if currentRound >= totalRounds {
            gameOver = true
            return
        }
        currentRound += 1
        currentCard = cards[currentRound - 1]
        roundResult = nil
        switchTeam()
        timer.reset()
        timer.start()
    }
    
    // MARK: - Team Logic
    private func switchTeam() {
        activeTeam = activeTeam == .red ? .blue : .red
    }
    
    // MARK: - Winner
    var winner: Team? {
        if redTeamScore > blueTeamScore { return .red }
        if blueTeamScore > redTeamScore { return .blue }
        return nil
    }
    
    var winningScore: Int {
        max(redTeamScore, blueTeamScore)
    }
}

// MARK: - Round Result
enum RoundResult {
    case correct, passed
}
