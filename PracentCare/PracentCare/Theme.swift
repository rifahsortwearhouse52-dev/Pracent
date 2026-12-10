import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: 1
        )
    }

    // Palette inspired by the fresh-grocery mint theme
    static let leaf = Color(hex: 0x2EBD85)
    static let leafDark = Color(hex: 0x1F9E6D)
    static let leafPale = Color(hex: 0xE2F5EB)
    static let mintSoft = Color(hex: 0xE8F6EF)
    static let cream = Color(hex: 0xFFF8EE)
    static let blush = Color(hex: 0xFDE9DE)
    static let ink = Color(hex: 0x223B30)
    static let subtle = Color(hex: 0x7C8B82)
    static let peachSoft = Color(hex: 0xFFEFD9)
    static let roseSoft = Color(hex: 0xFFE5E1)
    static let alertRed = Color(hex: 0xE05B4E)
}

/// Soft mint → cream gradient used across the app, like the reference design.
struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [.mintSoft, .cream, .blush],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct CardModifier: ViewModifier {
    var tint: Color = .white

    func body(content: Content) -> some View {
        content
            .padding(18)
            .background(tint)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: Color.ink.opacity(0.06), radius: 14, x: 0, y: 6)
    }
}

extension View {
    func card(tint: Color = .white) -> some View {
        modifier(CardModifier(tint: tint))
    }
}
