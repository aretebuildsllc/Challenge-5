import CoreGraphics

enum BoardLayout {
    static func detroitPreviewNodes() -> [BoardNode] {
        [
            BoardNode(id: 0, position: CGPoint(x: 120, y: 360), type: .free, connections: [1]),
            BoardNode(id: 1, position: CGPoint(x: 220, y: 300), type: .moneyGain, connections: [0, 2]),
            BoardNode(id: 2, position: CGPoint(x: 340, y: 280), type: .chance, connections: [1, 3]),
            BoardNode(id: 3, position: CGPoint(x: 450, y: 340), type: .miniGame, connections: [2, 4, 8]),
            BoardNode(id: 4, position: CGPoint(x: 560, y: 400), type: .moneyLoss, connections: [3, 5]),
            BoardNode(id: 5, position: CGPoint(x: 690, y: 390), type: .free, connections: [4, 6]),
            BoardNode(id: 6, position: CGPoint(x: 820, y: 320), type: .busRoute, connections: [5, 7]),
            BoardNode(id: 7, position: CGPoint(x: 930, y: 250), type: .peopleMover, connections: [6]),
            BoardNode(id: 8, position: CGPoint(x: 540, y: 220), type: .blackHole, connections: [3, 9]),
            BoardNode(id: 9, position: CGPoint(x: 700, y: 160), type: .moneyGain, connections: [8, 10]),
            BoardNode(id: 10, position: CGPoint(x: 860, y: 140), type: .free, connections: [9])
        ]
   






    }
}
