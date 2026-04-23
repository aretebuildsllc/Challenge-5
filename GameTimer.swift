import Foundation
import Combine

class GameTimer: ObservableObject {
    @Published var timeRemaining: Int
    @Published var isRunning: Bool = false
    @Published var isFinished: Bool = false
    
    private var timer: AnyCancellable?
    private let duration: Int
    
    init(duration: Int = 60) {
        self.duration = duration
        self.timeRemaining = duration
    }
    
    func start() {
        isRunning = true
        isFinished = false
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.stop()
                    self.isFinished = true
                }
            }
    }
    
    func stop() {
        timer?.cancel()
        isRunning = false
    }
    
    func reset() {
        stop()
        timeRemaining = duration
        isFinished = false
    }
}
