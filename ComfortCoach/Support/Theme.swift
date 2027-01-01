import SwiftUI

enum Theme {
    static let warmth = Color("Warmth")
    static let respect = Color("Respect")
    static let togetherness = Color("Togetherness")

    static let good = Color("Good")
    static let mixed = Color("Mixed")
    static let poor = Color("Poor")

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
