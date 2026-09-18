import SwiftUI

enum Theme {
    static let warmth = Color(red: 0.91, green: 0.45, blue: 0.38)
    static let respect = Color(red: 0.38, green: 0.55, blue: 0.82)
    static let togetherness = Color(red: 0.42, green: 0.66, blue: 0.53)

    static let good = Color(red: 0.31, green: 0.63, blue: 0.47)
    static let mixed = Color(red: 0.87, green: 0.63, blue: 0.27)
    static let poor = Color(red: 0.80, green: 0.36, blue: 0.33)

    static let canvas = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)

    static func tint(forScore score: Int) -> Color {
        switch score {
        case 70...: return good
        case 50..<70: return mixed
        default: return poor
        }
    }
}

extension View {
    /// Standard card treatment used across the app.
    func cardSurface(padding: CGFloat = 18) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
