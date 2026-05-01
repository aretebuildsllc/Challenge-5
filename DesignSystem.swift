import SwiftUI

// MARK: - Colors
extension Color {
    static let rcAsphalt      = Color(hex: "111111")
    static let rcSteel        = Color(hex: "8A8A8A")
    static let rcChrome       = Color(hex: "D4D4D4")
    static let rcEngineOrange = Color(hex: "FF6B00")
    static let rcRacingRed    = Color(hex: "CC1100")
    static let rcGoldStripe   = Color(hex: "D4A017")
    static let rcHeadlight    = Color(hex: "FFFDE7")
    static let rcMidnight     = Color(hex: "0A0A0A")
}

// MARK: - Hex Color Init
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Player Colors
extension Color {
    static let playerColors: [Color] = [
        .rcEngineOrange,
        .rcRacingRed,
        .blue,
        .green,
        .purple,
        .yellow
    ]
    
    static func playerColor(for index: Int) -> Color {
        playerColors[index % playerColors.count]
    }
}

// MARK: - Spacing
enum RCSpacing {
    static let xs: CGFloat = 8
    static let sm: CGFloat = 16
    static let md: CGFloat = 32
    static let lg: CGFloat = 64
    static let xl: CGFloat = 96
}

// MARK: - Corner Radius
enum RCRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
}
//
//  DesignSystem.swift
//  RyverCity
//
//  Created by Ashley Crockett on 4/20/26.
//

