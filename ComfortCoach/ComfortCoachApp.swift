import LeeoKit
import SwiftData
import SwiftUI

@main
struct ComfortCoachApp: App {

    private let container: ModelContainer = {
        let schema = Schema([Attempt.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Practice history is not worth crashing over — fall back to memory.
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try! ModelContainer(for: schema, configurations: [fallback])
        }
    }()

    init() {
        LeeoKit.bootstrap(ComfortSpec.self)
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
