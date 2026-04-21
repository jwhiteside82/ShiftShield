import SwiftUI

enum AppColors {
    // Primary brand — calming teal/green representing wellness & safety
    static let accent = Color("AccentTeal")
    static let accentGradientStart = Color("GradStart")
    static let accentGradientEnd = Color("GradEnd")

    // Semantic
    static let cardBackground = Color("CardBG")
    static let surfaceBackground = Color("SurfaceBG")
    static let primaryText = Color.primary
    static let subtleText = Color("SubtleText")
    static let warningAmber = Color("WarningAmber")
    static let positiveGreen = Color("PositiveGreen")
    static let heavyRed = Color("HeavyRed")

    // Gradients
    static var heroGradient: LinearGradient {
        LinearGradient(
            colors: [accentGradientStart, accentGradientEnd],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var moodGradient: LinearGradient {
        LinearGradient(
            colors: [positiveGreen, warningAmber, heavyRed],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
