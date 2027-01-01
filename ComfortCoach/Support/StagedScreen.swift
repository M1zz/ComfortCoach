import Foundation

/// Opens a given screen at launch so screenshots can be taken without tapping.
/// Only reads launch arguments in debug builds, e.g. `-tab 2 -case loss-pet -answer "…"`.
enum StagedScreen {
    static var tab: Int { value("tab").flatMap(Int.init) ?? 0 }
    static var scenario: Scenario? { value("case").flatMap(ScenarioLibrary.scenario(withID:)) }
    static var answer: String? { value("answer") }
    static var showsWords: Bool { value("words") != nil }
    static var opensSettings: Bool { value("settings") != nil }

    private static func value(_ key: String) -> String? {
        #if DEBUG
        UserDefaults.standard.string(forKey: key)
        #else
        nil
        #endif
    }
}
