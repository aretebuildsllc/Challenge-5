import Foundation

struct Player: Identifiable, Codable {
    let id: UUID
    var name: String
    var team: Team?
    var score: Int = 10
    
    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

enum Team: String, Codable {
    case red = "Red"
    case blue = "Blue"
}
