import SwiftUI

enum Theme {
    static let background = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.98, green: 0.97, blue: 0.95),
            Color(red: 0.93, green: 0.96, blue: 0.98)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accent = Color(red: 0.12, green: 0.20, blue: 0.36)
    static let softAccent = Color(red: 0.43, green: 0.78, blue: 0.70)
    static let card = Color.white
    static let textPrimary = Color(red: 0.10, green: 0.10, blue: 0.12)
    static let textSecondary = Color(red: 0.38, green: 0.42, blue: 0.48)
    static let border = Color.black.opacity(0.06)
}
