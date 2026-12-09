import SwiftUI

extension Color {
    /// Filled primary actions. White text on this green passes WCAG AA.
    static let sakoGreen = Color(red: 0.11, green: 0.48, blue: 0.20)

    /// Growth and success text, tuned per appearance so small labels keep AA contrast.
    static let sakoSuccessText = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.35, green: 0.85, blue: 0.50, alpha: 1)
            : UIColor(red: 0.11, green: 0.48, blue: 0.20, alpha: 1)
    })

    /// Line and bar marks, kept readable on both light and dark backgrounds.
    static let sakoChartLine = Color.sakoSuccessText

    /// Decline and error text, tuned per appearance so small labels keep AA contrast.
    static let sakoDangerText = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1.00, green: 0.45, blue: 0.42, alpha: 1)
            : UIColor(red: 0.70, green: 0.13, blue: 0.11, alpha: 1)
    })
}
