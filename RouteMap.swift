import Foundation
import CoreGraphics

// MARK: - Board Layout
// Coordinates mapped from designer's color-coded diagram
// Image coords scaled to 1920x1080, then Y-flipped for SpriteKit

struct RouteMap {
    
    // MARK: - Center (Woodward)
    static let woodwardPosition = CGPoint(x: 752, y: 665)
    
    // MARK: - Spirit Award Pool (white nodes)
    static let spiritAwardPool: [CGPoint] = [
        CGPoint(x: 699,  y: 896),  // top left inner
        CGPoint(x: 909,  y: 896),  // top right inner
        CGPoint(x: 646,  y: 665),  // center left
        CGPoint(x: 857,  y: 665),  // center right
        CGPoint(x: 699,  y: 434),  // bottom left inner
        CGPoint(x: 909,  y: 434),  // bottom right inner
    ]
    
    // MARK: - Special Spaces
    // River spaces — Belle Isle and Canada
    static let belleIslePosition = CGPoint(x: 860, y: 340)
    static let canadaPosition    = CGPoint(x: 790, y: 300)
    
    // MARK: - All Routes
    static let allRoutes: [RouteDefinition] = [
        topCenterRoute,
        topRightRoute,
        farRightRoute,
        leftRoute,
        bottomLeftRoute,
        bottomCenterRoute
    ]
    
    // MARK: - Top Center Route
    // GO(610,45) → curves down-left to inner ring
    static let topCenterRoute = RouteDefinition(
        route: .fort,
        label: "Fort St",
        region: "Downtown",
        color: (1.0, 0.5, 0.0),
        goPosition: CGPoint(x: 804, y: 1021),
        spaces: [
            SpaceDefinition(type: .go,       position: CGPoint(x: 804,  y: 1021)),
            SpaceDefinition(type: .miniGame, position: CGPoint(x: 804,  y: 939)),
            SpaceDefinition(type: .points,   position: CGPoint(x: 733,  y: 879)),
            SpaceDefinition(type: .pothole,  position: CGPoint(x: 633,  y: 824)),
            SpaceDefinition(type: .penalty,  position: CGPoint(x: 538,  y: 775)),
            SpaceDefinition(type: .points,   position: CGPoint(x: 470,  y: 735)),
            SpaceDefinition(type: .miniGameAlt, position: CGPoint(x: 422, y: 702)),
            SpaceDefinition(type: .busRoute, position: CGPoint(x: 396,  y: 677)),
        ]
    )
    
    // MARK: - Top Right Route
    // GO(960,45) → goes straight down to inner ring
    static let topRightRoute = RouteDefinition(
        route: .gratiot,
        label: "Gratiot",
        region: "East Side",
        color: (0.80, 0.13, 0.13),
        goPosition: CGPoint(x: 1266, y: 1021),
        spaces: [
            SpaceDefinition(type: .go,          position: CGPoint(x: 1266, y: 1021)),
            SpaceDefinition(type: .penalty,      position: CGPoint(x: 1266, y: 939)),
            SpaceDefinition(type: .points,       position: CGPoint(x: 1266, y: 859)),
            SpaceDefinition(type: .miniGame,     position: CGPoint(x: 1240, y: 782)),
            SpaceDefinition(type: .points,       position: CGPoint(x: 1187, y: 711)),
            SpaceDefinition(type: .penalty,      position: CGPoint(x: 1134, y: 649)),
            SpaceDefinition(type: .miniGameAlt,  position: CGPoint(x: 1095, y: 598)),
            SpaceDefinition(type: .busRoute,     position: CGPoint(x: 1067, y: 561)),
        ]
    )
    
    // MARK: - Far Right Route
    // GO(1170,215) → goes left to inner ring
    static let farRightRoute = RouteDefinition(
        route: .jefferson,
        label: "Jefferson",
        region: "East Side",
        color: (0.09, 0.37, 0.86),
        goPosition: CGPoint(x: 1543, y: 796),
        spaces: [
            SpaceDefinition(type: .go,       position: CGPoint(x: 1543, y: 796)),
            SpaceDefinition(type: .points,   position: CGPoint(x: 1477, y: 768)),
            SpaceDefinition(type: .miniGame, position: CGPoint(x: 1409, y: 739)),
            SpaceDefinition(type: .points,   position: CGPoint(x: 1343, y: 709)),
            SpaceDefinition(type: .penalty,  position: CGPoint(x: 1277, y: 677)),
            SpaceDefinition(type: .points,   position: CGPoint(x: 1211, y: 643)),
            SpaceDefinition(type: .miniGameAlt, position: CGPoint(x: 1147, y: 607)),
            SpaceDefinition(type: .busRoute, position: CGPoint(x: 1093, y: 577)),
        ]
    )
    
    // MARK: - Left Route
    // GO(195,450) → goes right across to inner ring
    static let leftRoute = RouteDefinition(
        route: .grandRiver,
        label: "Grand River",
        region: "West Side",
        color: (0.5, 0.2, 0.8),
        goPosition: CGPoint(x: 257, y: 665),
        spaces: [
            SpaceDefinition(type: .go,          position: CGPoint(x: 257,  y: 665)),
            SpaceDefinition(type: .points,       position: CGPoint(x: 354,  y: 665)),
            SpaceDefinition(type: .penalty,      position: CGPoint(x: 448,  y: 665)),
            SpaceDefinition(type: .points,       position: CGPoint(x: 540,  y: 665)),
            SpaceDefinition(type: .miniGame,     position: CGPoint(x: 625,  y: 665)),
            SpaceDefinition(type: .points,       position: CGPoint(x: 699,  y: 665)),
            SpaceDefinition(type: .miniGameAlt,  position: CGPoint(x: 754,  y: 665)),
            SpaceDefinition(type: .busRoute,     position: CGPoint(x: 646,  y: 665)),
        ]
    )
    
    // MARK: - Bottom Left Route
    // GO(195,620) → goes up-right to inner ring
    static let bottomLeftRoute = RouteDefinition(
        route: .michigan,
        label: "Michigan Ave",
        region: "Dearborn",
        color: (0.13, 0.60, 0.13),
        goPosition: CGPoint(x: 257, y: 434),
        spaces: [
            SpaceDefinition(type: .go,          position: CGPoint(x: 257,  y: 434)),
            SpaceDefinition(type: .points,       position: CGPoint(x: 340,  y: 461)),
            SpaceDefinition(type: .miniGame,     position: CGPoint(x: 422,  y: 490)),
            SpaceDefinition(type: .points,       position: CGPoint(x: 500,  y: 519)),
            SpaceDefinition(type: .penalty,      position: CGPoint(x: 573,  y: 547)),
            SpaceDefinition(type: .points,       position: CGPoint(x: 638,  y: 572)),
            SpaceDefinition(type: .miniGameAlt,  position: CGPoint(x: 695,  y: 593)),
            SpaceDefinition(type: .busRoute,     position: CGPoint(x: 699,  y: 434)),
        ]
    )
    
    // MARK: - Bottom Center Route
    // Bottom center GO → goes up to inner ring
    static let bottomCenterRoute = RouteDefinition(
        route: .woodward,
        label: "Woodward",
        region: "New Center",
        color: (0.83, 0.63, 0.09),
        goPosition: CGPoint(x: 752, y: 980),
        spaces: [
            SpaceDefinition(type: .go,       position: CGPoint(x: 752,  y: 980)),
            SpaceDefinition(type: .points,   position: CGPoint(x: 740,  y: 900)),
            SpaceDefinition(type: .penalty,  position: CGPoint(x: 726,  y: 822)),
            SpaceDefinition(type: .points,   position: CGPoint(x: 714,  y: 750)),
            SpaceDefinition(type: .pothole,  position: CGPoint(x: 704,  y: 684)),
            SpaceDefinition(type: .chance,   position: CGPoint(x: 696,  y: 626)),
            SpaceDefinition(type: .miniGame, position: CGPoint(x: 690,  y: 576)),
            SpaceDefinition(type: .busRoute, position: CGPoint(x: 686,  y: 536)),
        ]
    )
    
    // MARK: - Bus Route Overlays (orange lines)
    // Connect the inner ring bus stops
    static let orangeBusConnections: [CGPoint] = [
        CGPoint(x: 396,  y: 677),
        CGPoint(x: 646,  y: 665),
        CGPoint(x: 699,  y: 665),
        CGPoint(x: 857,  y: 665),
        CGPoint(x: 1067, y: 561),
        CGPoint(x: 1093, y: 577),
        CGPoint(x: 857,  y: 665),
        CGPoint(x: 752,  y: 648),
        CGPoint(x: 699,  y: 434),
        CGPoint(x: 396,  y: 677),
    ]
    
    static let purpleBusConnections: [CGPoint] = [
        CGPoint(x: 396,  y: 677),
        CGPoint(x: 699,  y: 434),
        CGPoint(x: 909,  y: 434),
        CGPoint(x: 1093, y: 577),
        CGPoint(x: 909,  y: 596),
        CGPoint(x: 699,  y: 896),
        CGPoint(x: 396,  y: 677),
    ]
    
    // MARK: - Rings
    static let outerRing: [CGPoint] = [
        CGPoint(x: 804,  y: 1021),
        CGPoint(x: 1266, y: 1021),
        CGPoint(x: 1543, y: 796),
        CGPoint(x: 257,  y: 665),
        CGPoint(x: 257,  y: 434),
        CGPoint(x: 752,  y: 980),
        CGPoint(x: 804,  y: 1021),
    ]
    
    static let middleRing: [CGPoint] = [
        CGPoint(x: 699,  y: 896),
        CGPoint(x: 909,  y: 896),
        CGPoint(x: 1093, y: 577),
        CGPoint(x: 857,  y: 665),
        CGPoint(x: 699,  y: 434),
        CGPoint(x: 396,  y: 677),
        CGPoint(x: 699,  y: 896),
    ]
}

// MARK: - Route Definition
struct RouteDefinition {
    let route: Route
    let label: String
    let region: String
    let color: (CGFloat, CGFloat, CGFloat)
    let goPosition: CGPoint
    let spaces: [SpaceDefinition]
}

// MARK: - Space Definition
struct SpaceDefinition {
    let type: SpaceType
    let position: CGPoint
    var landmark: Landmark? = nil
    
    var color: SpaceColor {
        switch type {
        case .go:           return .green
        case .points:       return .blue
        case .penalty:      return .red
        case .pothole:      return .black
        case .chance:       return .yellow
        case .busRoute:     return .purple
        case .miniGame:     return .miniGreen
        case .miniGameAlt:  return .teal
        case .spiritAward:  return .largeBlue
        case .cornerStore:  return .gold
        }
    }
}

// MARK: - Space Color
enum SpaceColor {
    case green, blue, red, black, yellow, purple, largeBlue, gold, miniGreen, teal
    
    var rgb: (CGFloat, CGFloat, CGFloat) {
        switch self {
        case .green:     return (0.13, 0.70, 0.13)
        case .blue:      return (0.09, 0.37, 0.86)
        case .red:       return (0.80, 0.07, 0.07)
        case .black:     return (0.10, 0.10, 0.10)
        case .yellow:    return (0.95, 0.85, 0.10)
        case .purple:    return (0.40, 0.20, 0.80)
        case .largeBlue: return (0.05, 0.20, 0.70)
        case .gold:      return (0.83, 0.63, 0.09)
        case .miniGreen: return (0.0,  0.80, 0.20)
        case .teal:      return (0.0,  0.70, 0.70)
        }
    }
}
