import CoreGraphics
import SwiftUI

struct BoardNode: Identifiable, Equatable {
    let id: Int
    let position: CGPoint
    let type: BoardNodeType
    let connections: [Int]
}

enum BoardNodeType: String, CaseIterable {
    case free
    case moneyGain
    case moneyLoss
    case chance
    case miniGame
    case blackHole
    case busRoute
    case peopleMover
    
    var displayName: String {
        switch self {
        case .free:
            return "Free"
        case .moneyGain:
            return "+$10"
        case .moneyLoss:
            return "-$5"
        case .chance:
            return "Chance"
        case .miniGame:
            return "Mini-Game"
        case .blackHole:
            return "Black Hole"
        case .busRoute:
            return "Bus Route"
        case .peopleMover:
            return "People Mover"
            
        }
    }
    
    var color: Color {
        switch self {
        case .free:
            return .pink
        case .moneyGain:
            return .green
        case .moneyLoss:
            return .red
        case .chance:
            return .orange
        case .miniGame:
            return .purple
        case .blackHole:
            return .black
        case .busRoute:
            return .blue
        case .peopleMover:
            return .cyan
        }
    }
}
