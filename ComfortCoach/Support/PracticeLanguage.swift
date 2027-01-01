import Foundation

/// The language a practice round happens in: which cases are shown, which
/// phrase rules score the answer, and which recognizer listens.
enum PracticeLanguage {
    case korean
    case english

    /// Follows the language the app itself is shown in.
    static let current: PracticeLanguage =
        Bundle.main.preferredLocalizations.first?.hasPrefix("ko") == true ? .korean : .english

    var speechLocale: Locale {
        switch self {
        case .korean: return Locale(identifier: "ko-KR")
        case .english: return Locale(identifier: "en-US")
        }
    }

    var literalRules: [PhrasePattern] {
        switch self {
        case .korean: return PhraseRules.literal
        case .english: return EnglishPhraseRules.literal
        }
    }

    var proximityRules: [ProximityPattern] {
        switch self {
        case .korean: return PhraseRules.proximity
        case .english: return EnglishPhraseRules.proximity
        }
    }
}
