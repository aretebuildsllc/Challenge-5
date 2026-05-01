import SwiftUI
import Combine

struct DiceRollView: View {
    let result: Int
    let playerName: String
    let playerColor: Color
    @State private var rolling = true
    @State private var displayNumber = 1
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var finalScale: CGFloat = 1.0
    
    var onComplete: () -> Void
    
    let timer = Timer.publish(every: 0.08, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // Dim background
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: RCSpacing.lg) {
                
                // Player name
                Text("\(playerName.uppercased()) ROLLS")
                    .font(.system(size: 36, weight: .black, design: .monospaced))
                    .foregroundColor(playerColor)
                    .kerning(4)
                
                // Dice face
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.rcMidnight)
                        .frame(width: 200, height: 200)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(playerColor, lineWidth: 4)
                        )
                        .shadow(color: playerColor.opacity(0.5), radius: 20)
                    
                    Text("\(displayNumber)")
                        .font(.system(size: 100, weight: .black, design: .monospaced))
                        .foregroundColor(rolling ? .rcSteel : playerColor)
                        .scaleEffect(finalScale)
                        .animation(.spring(response: 0.3, dampingFraction: 0.5), value: finalScale)
                }
                .scaleEffect(scale)
                .opacity(opacity)
                
                // Dots indicator
                HStack(spacing: 12) {
                    ForEach(1...6, id: \.self) { num in
                        Circle()
                            .fill(num == result && !rolling ? playerColor : Color.rcSteel.opacity(0.3))
                            .frame(width: 16, height: 16)
                            .animation(.easeInOut(duration: 0.2), value: rolling)
                    }
                }
            }
        }
        .onAppear {
            // Animate in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
            
            // Stop rolling after 1.2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                rolling = false
                displayNumber = result
                
                // Punch animation on final number
                withAnimation {
                    finalScale = 1.3
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation {
                        finalScale = 1.0
                    }
                }
                
                // Dismiss after showing result
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        opacity = 0
                        scale = 0.8
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onComplete()
                    }
                }
            }
        }
        .onReceive(timer) { _ in
            if rolling {
                displayNumber = Int.random(in: 1...6)
            }
        }
    }
}
