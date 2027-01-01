import XCTest
@testable import ComfortCoach

/// A case that says "don't say this" must also notice when someone says it.
final class TrapTests: XCTestCase {
    func testEveryQuotedTrapIsPointedOut() {
        for (language, cases) in [(PracticeLanguage.korean, ScenarioLibrary.korean), (.english, ScenarioLibrary.english)] {
            var checked = 0
            for scenario in cases {
                let pieces = scenario.trap.components(separatedBy: CharacterSet(charactersIn: "\"\u{201C}\u{201D}"))
                for index in stride(from: 1, to: pieces.count, by: 2) {
                    let result = ComfortEvaluator.evaluate(transcript: pieces[index], scenario: scenario, language: language)
                    XCTAssertFalse(result.harmfulHits.isEmpty, "\(scenario.id): \(pieces[index])")
                    checked += 1
                }
            }
            XCTAssertGreaterThan(checked, 10)
        }
    }

    func testModelAnswersHaveNothingToPointOut() {
        for (language, cases) in [(PracticeLanguage.korean, ScenarioLibrary.korean), (.english, ScenarioLibrary.english)] {
            for scenario in cases {
                for answer in scenario.modelAnswers {
                    let result = ComfortEvaluator.evaluate(transcript: answer, scenario: scenario, language: language)
                    XCTAssertTrue(result.harmfulHits.isEmpty, "\(scenario.id): \(answer)")
                }
            }
        }
    }
}
