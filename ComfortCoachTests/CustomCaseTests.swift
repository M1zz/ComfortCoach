import XCTest
@testable import ComfortCoach

final class CustomCaseTests: XCTestCase {
    func testNeedsBothAPersonAndTheirWords() {
        XCTAssertNil(Scenario.custom(relationship: " ", utterance: "힘들어", category: .vague))
        XCTAssertNil(Scenario.custom(relationship: "친구", utterance: "\n", category: .vague))
    }

    func testWrittenCaseIsScoredAndKept() throws {
        let scenario = try XCTUnwrap(Scenario.custom(relationship: "친구", utterance: "요즘 너무 지쳐", category: .work))
        let result = ComfortEvaluator.evaluate(transcript: "울지 마. 힘내.", scenario: scenario, language: .korean)
        XCTAssertFalse(result.harmfulHits.isEmpty)
        let attempt = Attempt(scenario: scenario, evaluation: result, wasSpoken: false)
        XCTAssertEqual(attempt.scenarioTitle, "요즘 너무 지쳐")
        XCTAssertNotNil(attempt.evaluation)
        XCTAssertTrue(scenario.isCustom)
        XCTAssertFalse(ScenarioLibrary.korean.contains(where: \.isCustom))
    }
}
