enum GamePhase: String {
    case spin
    case moving
    case event
    case awaitingRouteChoice
    case miniGame
    case turnEnd
    case gameOver
    
    var title: String {
        switch self {
        case .spin:
            return "Spin"
        case .moving:
            return "Moving"
        case .event:
            return "Node Event"
        case .awaitingRouteChoice:
            return "Choose Route"
        case .miniGame:
            return "Mini-Game"
        case .turnEnd:
            return "Turn End"
        case .gameOver:
            return "Game Over"
        }
    }
}
