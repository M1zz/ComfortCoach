import SwiftData

enum HistoryStore {
    /// The iCloud entitlement is only for feedback and backups. Without `.none`, SwiftData
    /// would pick up that container and sync practice history through it.
    static func container(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([Attempt.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    /// Practice history is not worth crashing over, so a broken store falls back to memory.
    static func open() -> ModelContainer {
        (try? container()) ?? (try! container(inMemory: true))
    }
}
