import Foundation

struct Player: Identifiable, Codable {
    let id: UUID
    var name: String
    var team: Team?
    var score: Int = 0
    var route: Route?
    var spaceIndex: Int = 0
    var spiritAwards: Int = 0
    var skipNextTurn: Bool = false
    var hasBlackSuburban: Bool = false
    var items: [StoreItem] = []
    var atWoodward: Bool = false
    
    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

enum Team: String, Codable {
    case red = "Red"
    case blue = "Blue"
}
