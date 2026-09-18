import Foundation

/// A category groups scenarios by the kind of pain the other person is in.
enum ScenarioCategory: String, Codable, CaseIterable, Identifiable {
    case loss = "상실"
    case failure = "실패"
    case relationship = "관계"
    case health = "건강"
    case work = "일"
    case family = "가족"
    case selfBlame = "자책"
    case vague = "설명하기 어려운"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .loss: return "leaf"
        case .failure: return "arrow.uturn.down"
        case .relationship: return "person.2"
        case .health: return "heart.text.square"
        case .work: return "briefcase"
        case .family: return "house"
        case .selfBlame: return "exclamationmark.bubble"
        case .vague: return "cloud.fog"
        }
    }
}

enum Difficulty: Int, Codable, CaseIterable, Comparable, Identifiable {
    case easy = 1
    case medium = 2
    case hard = 3

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .easy: return "기본"
        case .medium: return "보통"
        case .hard: return "어려움"
        }
    }

    static func < (lhs: Difficulty, rhs: Difficulty) -> Bool { lhs.rawValue < rhs.rawValue }
}

/// One practice case: a situation, the line the other person actually says,
/// and the trap most people fall into when they answer it.
struct Scenario: Identifiable, Hashable, Codable {
    let id: String
    let category: ScenarioCategory
    let difficulty: Difficulty
    /// Short headline shown in lists.
    let title: String
    /// Who the other person is, in one line ("6년 함께한 반려견을 보낸 친구").
    let relationship: String
    /// Background the practitioner needs before answering.
    let situation: String
    /// The exact line the other person says. This is what you respond to.
    let utterance: String
    /// The mistake this case is designed to surface.
    let trap: String
    /// Two reference answers. Not "the right answer" — just answers that work.
    let modelAnswers: [String]
    /// What specifically matters in this case.
    let focusPoints: [String]

    static func == (lhs: Scenario, rhs: Scenario) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
