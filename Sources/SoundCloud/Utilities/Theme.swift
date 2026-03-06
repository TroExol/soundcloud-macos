import SwiftUI

enum Theme {
    static let background = Color(hex: 0x111111)
    static let cardBackground = Color(hex: 0x1A1A1A)
    static let accent = Color(hex: 0xFF5500)
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: 0x999999)
    static let cornerRadius: CGFloat = 8
    static let buttonCornerRadius: CGFloat = 4
}

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
