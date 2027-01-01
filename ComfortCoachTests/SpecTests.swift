import LeeoKit
import XCTest
@testable import ComfortCoach

final class SpecTests: XCTestCase {
    func testSpecIsReleasable() {
        let errors = LeeoPreflight.audit(ComfortSpec.self).filter { $0.severity == .error }
        XCTAssertTrue(errors.isEmpty, "\(errors)")
    }

    func testSiriHasWordsForEverySituation() {
        XCTAssertEqual(Set(ComfortSituation.allCases.map(\.category)), Set(ScenarioCategory.allCases))
        for category in ScenarioCategory.allCases {
            XCTAssertTrue(ScenarioLibrary.korean.contains { $0.category == category })
            XCTAssertTrue(ScenarioLibrary.english.contains { $0.category == category })
        }
    }
}
