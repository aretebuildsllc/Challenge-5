import SwiftUI

struct PlayerCardView: View {
    let player: Player
    let isActive: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Circle()
                    .fill(player.tokenColor)
                    .frame(width: 18, height: 18)
                
                Text(player.name)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
            }
            
            Label("$\(player.money)", systemImage: "dollarsign.circle.fill")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))
        }
        
        Label("\(player.stars) stars", systemImage: "star.fill")
            .font(.headline)
            .foregroundStyle(.yellow)
        
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(isActive ? player.tokenColor.opacity(0.28) : Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(isActive ? .white.opacity(0.8) : .white.opacity(0.08), lineWidth: isActive ? 3 : 1)
            )
    }
}
