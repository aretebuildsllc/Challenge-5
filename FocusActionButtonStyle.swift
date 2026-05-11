import SwiftUI

struct FocusActionButtonStyle: ButtonStyle {
    func makeBody(configuration: ButtonStyle.Configuration) -> some View {
        FocusActionButton(configuration: configuration)
    }
}

private struct FocusActionButton: View {
    @Environment(\.isEnabled) private var isEnabled
    
    let configuration: ButtonStyle.Configuration
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        configuration.label
        .foregroundStyle(.white)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(border)
        .scaleEffect(scale)
        .opacity(isEnabled ? 1.0 : 0.45)
        .animation(.easeOut(duration: 0.18), value: configuration.isPressed)
        .animation(.easeOut(duration: 0.18), value: isFocused)
        .focusable(isEnabled)
        .focused($isFocused)
    }
    
    private var background: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(isFocused ? Color(red: 0.04, green: 0.57, blue: 0.94) : Color.white.opacity(0.14))
            .shadow(color: isFocused ? .white.opacity(0.28) : .clear, radius: 18)
    }
    
    private var border: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .stroke(isFocused ? .white : .white.opacity(0.08), lineWidth: isFocused ? 4 : 1)
    }
    
    private var scale: CGFloat {
        if configuration.isPressed {
            return 0.97
        }
        
        return isFocused ? 1.06 : 1.0
    }
}
