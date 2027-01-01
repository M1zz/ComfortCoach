import SwiftData
import XCTest
@testable import ComfortCoach

private func score(_ text: String, _ language: PracticeLanguage) -> Evaluation {
    let cases = language == .korean ? ScenarioLibrary.korean : ScenarioLibrary.english
    return ComfortEvaluator.evaluate(transcript: text, scenario: cases[0], language: language)
}

final class KoreanFeedbackTests: XCTestCase {
    func testModelAnswersScoreWell() {
        for scenario in ScenarioLibrary.korean {
            for answer in scenario.modelAnswers {
                XCTAssertGreaterThanOrEqual(score(answer, .korean).overall, 70, answer)
            }
        }
    }

    func testHurtfulAnswersScoreLowAndArePointedOut() {
        for answer in ["울지 마. 괜찮아질 거야. 시간이 약이더라.", "그러게 내가 뭐랬어. 너무 예민하게 굴지 마.", "별거 아니야. 다들 그래. 긍정적으로 생각해."] {
            let result = score(answer, .korean)
            XCTAssertLessThan(result.overall, 55, answer)
            XCTAssertFalse(result.harmfulHits.isEmpty, answer)
        }
    }

    func testDisownedPhraseIsNotPenalized() {
        XCTAssertTrue(score("괜찮아질 거라는 말은 안 할게.", .korean).harmfulHits.isEmpty)
    }
}

final class EnglishFeedbackTests: XCTestCase {
    func testModelAnswersScoreWell() {
        for scenario in ScenarioLibrary.english {
            for answer in scenario.modelAnswers {
                let result = score(answer, .english)
                XCTAssertGreaterThanOrEqual(result.overall, 70, answer)
                XCTAssertTrue(result.harmfulHits.isEmpty, answer)
            }
        }
    }

    func testHurtfulAnswersScoreLowAndArePointedOut() {
        for answer in ["Don't cry. It'll be okay. Time heals.", "I told you so. You're being too sensitive.", "At least nobody got hurt. You need to move on."] {
            let result = score(answer, .english)
            XCTAssertLessThan(result.overall, 55, answer)
            XCTAssertFalse(result.harmfulHits.isEmpty, answer)
        }
    }

    func testMatchesWholeWordsOnly() {
        XCTAssertTrue(score("We shared a huge meal.", .english).hits.isEmpty)
    }

    func testHighlightsTheOriginalWords() {
        let text = "Well… it\u{2019}s NOT your fault, okay?"
        let hit = score(text, .english).hits.first
        XCTAssertEqual(hit?.matchedText, "NOT your fault")
        XCTAssertEqual(hit.map { String(Array(text)[$0.range]) }, "NOT your fault")
    }
}

final class CaseLibraryTests: XCTestCase {
    func testBothLanguagesHaveTheSameCompleteCases() {
        XCTAssertEqual(ScenarioLibrary.korean.map(\.id), ScenarioLibrary.english.map(\.id))
        XCTAssertEqual(Set(ScenarioLibrary.english.map(\.id)).count, 18)
        for scenario in ScenarioLibrary.korean + ScenarioLibrary.english {
            XCTAssertFalse(scenario.utterance.isEmpty)
            XCTAssertEqual(scenario.modelAnswers.count, 2, scenario.id)
        }
    }

    func testNextCaseIsAlwaysDifferent() {
        let first = ScenarioLibrary.all[0].id
        for _ in 0..<50 { XCTAssertNotEqual(ScenarioLibrary.random(excluding: first).id, first) }
    }
}

final class HistoryTests: XCTestCase {
    @MainActor
    func testAttemptKeepsItsFullFeedback() throws {
        let container = try ModelContainer(for: Attempt.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let scenario = ScenarioLibrary.korean[0]
        let result = score("울지 마. 그냥 옆에 있을게.", .korean)
        container.mainContext.insert(Attempt(scenario: scenario, evaluation: result, wasSpoken: false))
        try container.mainContext.save()

        let saved = try XCTUnwrap(ModelContext(container).fetch(FetchDescriptor<Attempt>()).first)
        XCTAssertEqual(saved.scenarioID, scenario.id)
        XCTAssertEqual(saved.evaluation, result)
    }
}
