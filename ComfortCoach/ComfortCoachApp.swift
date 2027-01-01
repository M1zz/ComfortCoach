import LeeoKit
import SwiftData
import SwiftUI

@main
struct ComfortCoachApp: App {

    private let container: ModelContainer

    init() {
        // First, so a scheduled restore finishes before the history opens.
        LeeoKit.bootstrap(ComfortSpec.self)
        container = HistoryStore.open()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .leeoCelebrations(appName: ComfortSpec.displayName)
                .leeoSatisfactionCheck(ComfortSpec.self)
                .leeoFeedbackReplyNotice(ComfortSpec.self)
        }
        .modelContainer(container)
    }
}
