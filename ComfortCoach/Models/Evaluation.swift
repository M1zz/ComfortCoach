import Foundation
import SwiftUI

/// The behaviours the evaluator looks for in a spoken response.
enum Signal: String, Codable, CaseIterable, Identifiable {
    // Helpful
    case validation      // 감정을 인정하는 말
    case curiosity       // 더 듣겠다는 열린 질문
    case presence        // 곁에 있겠다는 약속, 구체적 도움
    case ownUncertainty  // "무슨 말을 해야 할지 모르겠어" 같은 정직함

    // Harmful
    case minimizing      // 축소하거나 성급하게 긍정으로 넘김
    case judging         // 판단, 비난, 훈계
    case advising        // 허락 없는 조언과 해결책
    case hijacking       // 내 이야기로 주제를 가져감
    case shuttingDown    // 감정 표현 자체를 중단시킴

    var id: String { rawValue }

    var isHelpful: Bool {
        switch self {
        case .validation, .curiosity, .presence, .ownUncertainty: return true
        case .minimizing, .judging, .advising, .hijacking, .shuttingDown: return false
        }
    }

    var label: String {
        switch self {
        case .validation: return String(localized: "감정 인정")
        case .curiosity: return String(localized: "열린 질문")
        case .presence: return String(localized: "곁에 있기")
        case .ownUncertainty: return String(localized: "정직한 머뭇거림")
        case .minimizing: return String(localized: "축소·성급한 긍정")
        case .judging: return String(localized: "판단·훈계")
        case .advising: return String(localized: "허락 없는 조언")
        case .hijacking: return String(localized: "주제 가로채기")
        case .shuttingDown: return String(localized: "감정 차단")
        }
    }

    var explanation: String {
        switch self {
        case .validation:
            return String(localized: "상대의 감정에 이름을 붙이고 그럴 만하다고 말해주는 표현입니다. 위로의 핵심이고, 이것 하나만 있어도 대화가 무너지지 않습니다.")
        case .curiosity:
            return String(localized: "닫힌 질문이 아니라 더 말하게 하는 질문입니다. 상대가 스스로 정리할 시간을 만들어 줍니다.")
        case .presence:
            return String(localized: "말이 아니라 존재로 하는 위로입니다. 특히 \"필요하면 연락해\"가 아니라 시점과 행동이 정해진 제안이 효과적입니다.")
        case .ownUncertainty:
            return String(localized: "모르겠다고 말하는 건 약점이 아닙니다. 어설픈 정답보다 훨씬 잘 닿습니다.")
        case .minimizing:
            return String(localized: "지금의 고통을 건너뛰고 결말부터 말하는 표현입니다. 위로하려는 의도와 반대로, 감정이 부정당했다는 느낌을 줍니다.")
        case .judging:
            return String(localized: "상대의 선택이나 감정을 평가하는 표현입니다. 위로를 구하러 온 사람이 방어를 시작하게 만듭니다.")
        case .advising:
            return String(localized: "묻지 않은 해결책입니다. 필요할 수도 있지만, 먼저 물어보지 않으면 \"내 말은 안 들었구나\"로 전달됩니다.")
        case .hijacking:
            return String(localized: "공감하려고 꺼낸 내 경험이 대화의 주인공을 바꿔버립니다. 짧게 스치면 괜찮지만 길어지면 위로가 사라집니다.")
        case .shuttingDown:
            return String(localized: "감정 표현 자체를 멈추라는 신호입니다. 슬픔은 표현될수록 짧아지는데, 이 표현은 반대로 작동합니다.")
        }
    }

    var symbolName: String {
        switch self {
        case .validation: return "heart.circle.fill"
        case .curiosity: return "questionmark.circle.fill"
        case .presence: return "figure.2.arms.open"
        case .ownUncertainty: return "hand.raised.fill"
        case .minimizing: return "arrow.down.right.circle.fill"
        case .judging: return "gavel.fill"
        case .advising: return "wrench.and.screwdriver.fill"
        case .hijacking: return "arrow.triangle.branch"
        case .shuttingDown: return "speaker.slash.fill"
        }
    }
}

/// A single matched phrase inside the user's response.
struct SignalHit: Identifiable, Hashable, Codable {
    var id: String { "\(signal.rawValue)-\(matchedText)-\(range.lowerBound)" }
    let signal: Signal
    /// How heavily this particular phrase counts.
    let weight: Int
    /// The literal substring that triggered the match, for highlighting.
    let matchedText: String
    /// Character offsets into the normalized transcript.
    let range: Range<Int>
    /// Suggested replacement, when there is an obvious one.
    let rewrite: String?
}

/// The three axes the app scores. Kept small on purpose — more axes make the
/// feedback harder to act on.
enum ScoreAxis: String, CaseIterable, Identifiable {
    case warmth       // 따뜻함: did you acknowledge the feeling?
    case respect      // 존중: did you avoid judging / fixing?
    case togetherness // 함께함: did you stay in their story and offer presence?

    var id: String { rawValue }

    var label: String {
        switch self {
        case .warmth: return String(localized: "따뜻함")
        case .respect: return String(localized: "존중")
        case .togetherness: return String(localized: "함께함")
        }
    }

    var question: String {
        switch self {
        case .warmth: return String(localized: "상대의 감정을 인정했는가")
        case .respect: return String(localized: "판단하거나 고치려 들지 않았는가")
        case .togetherness: return String(localized: "상대의 이야기에 머물렀는가")
        }
    }

    var tint: Color {
        switch self {
        case .warmth: return Theme.warmth
        case .respect: return Theme.respect
        case .togetherness: return Theme.togetherness
        }
    }
}

struct Evaluation: Codable, Hashable {
    let transcript: String
    let warmth: Int
    let respect: Int
    let togetherness: Int
    let hits: [SignalHit]
    let wordCount: Int
    /// Short headline verdict.
    let verdict: String
    /// One thing to change next time. The single most useful output of the app.
    let oneChange: String
    /// A rewritten version of the user's own sentence, built from their words.
    let suggestedRewrite: String?

    /// One hurtful phrase is what people remember, so an answer that has one never reaches the "good" band.
    var overall: Int {
        let average = Int((Double(warmth) * 0.40 + Double(respect) * 0.35 + Double(togetherness) * 0.25).rounded())
        return harmfulHits.isEmpty ? average : min(average, 69)
    }

    func score(for axis: ScoreAxis) -> Int {
        switch axis {
        case .warmth: return warmth
        case .respect: return respect
        case .togetherness: return togetherness
        }
    }

    var helpfulHits: [SignalHit] { hits.filter { $0.signal.isHelpful } }
    var harmfulHits: [SignalHit] { hits.filter { !$0.signal.isHelpful } }

    var grade: String {
        switch overall {
        case 85...: return String(localized: "잘 닿았습니다")
        case 70..<85: return String(localized: "대체로 좋습니다")
        case 55..<70: return String(localized: "절반쯤 닿았습니다")
        case 40..<55: return String(localized: "의도는 좋았지만")
        default: return String(localized: "다시 해봐요")
        }
    }

    var gradeTint: Color {
        switch overall {
        case 70...: return Theme.good
        case 50..<70: return Theme.mixed
        default: return Theme.poor
        }
    }
}
