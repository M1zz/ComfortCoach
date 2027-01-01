import SwiftUI

enum Theme {
    static let warmth = Color("Warmth")
    static let respect = Color("Respect")
    static let togetherness = Color("Togetherness")

    static let good = Color("Good")
    static let mixed = Color("Mixed")
    static let poor = Color("Poor")

    /// Secondary text that still meets 4.5:1 on cards and canvas.
    static let muted = Color("Muted")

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
    /// Keeps lines short enough to read on iPad.
    func readableColumn() -> some View {
        self
            .frame(maxWidth: 680)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
    }

    /// Standard card treatment used across the app.
    func cardSurface(padding: CGFloat = 18) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
