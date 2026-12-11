import SwiftData

/// The on-device database. Build one in the composition root and hand it to every SwiftData repository.
public struct PersistenceStore: Sendable {
    let container: ModelContainer

    private static let models: [any PersistentModel.Type] = [
        UserProfileRecord.self,
        WeightEntryRecord.self,
        DailyTargetsRecord.self,
    ]

    private init(isStoredInMemoryOnly: Bool) throws {
        container = try ModelContainer(
            for: Schema(Self.models),
            configurations: ModelConfiguration(isStoredInMemoryOnly: isStoredInMemoryOnly)
        )
    }

    public static func onDevice() throws -> PersistenceStore {
        try PersistenceStore(isStoredInMemoryOnly: false)
    }

    /// For tests and previews: empty on every launch.
    public static func inMemory() throws -> PersistenceStore {
        try PersistenceStore(isStoredInMemoryOnly: true)
    }
}
