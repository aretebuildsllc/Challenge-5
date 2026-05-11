import SwiftUI

struct Player: Identifiable, Equatable {
        let id: UUID
        var name: String
        var currentNode: Int
        var money: Int
        var stars: Int
        var colorName: String
    
    init(
        id: UUID = UUID(),
        name: String,
        currentNode: Int,
        money: Int = 100,
        stars: Int = 0,
        colorName: String
    ) {
        self.id = id
        self.name = name
        self.currentNode = currentNode
        self.money = money
        self.stars = stars
        self.colorName = colorName
    }
    
    var tokenColor: Color {
        switch colorName {
        case "teal":
            return .teal
        case "orange":
            return .orange
        case "pink":
            return .pink
        case "yellow":
            return .yellow
        case "indigo":
            return .indigo
        case "mint":
            return .mint
        default:
            return .white
        }
    }
        
}
