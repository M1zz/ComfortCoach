import Foundation
import SwiftData

/// One saved practice round. Scores are stored as plain scalars so history and
/// charts stay cheap; the full evaluation is archived alongside as JSON.
@Model
final class Attempt {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var scenarioID: String = ""
    var scenarioTitle: String = ""
    var categoryRaw: String = ""
    var transcript: String = ""
    var warmth: Int = 0
    var respect: Int = 0
    var togetherness: Int = 0
    var overall: Int = 0
    var oneChange: String = ""
    /// JSON-encoded `Evaluation`, so the detail screen can show the full breakdown.
    var evaluationData: Data?
    /// Whether the user typed instead of speaking. Useful when reviewing history.
    var wasSpoken: Bool = true

    init(scenario: Scenario, evaluation: Evaluation, wasSpoken: Bool) {
        self.id = UUID()
        self.createdAt = Date()
        self.scenarioID = scenario.id
        self.scenarioTitle = scenario.title
        self.categoryRaw = scenario.category.rawValue
        self.transcript = evaluation.transcript
        self.warmth = evaluation.warmth
        self.respect = evaluation.respect
        self.togetherness = evaluation.togetherness
        self.overall = evaluation.overall
        self.oneChange = evaluation.oneChange
        self.evaluationData = try? JSONEncoder().encode(evaluation)
        self.wasSpoken = wasSpoken
    }

    var evaluation: Evaluation? {
        guard let evaluationData else { return nil }
        return try? JSONDecoder().decode(Evaluation.self, from: evaluationData)
    }

    var category: ScenarioCategory? { ScenarioCategory(rawValue: categoryRaw) }
}
