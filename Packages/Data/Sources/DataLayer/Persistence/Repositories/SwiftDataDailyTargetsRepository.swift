import Domain
import Foundation
import SwiftData

/// Versioned targets: every save inserts a version, so past days keep the targets that applied to them.
public actor SwiftDataDailyTargetsRepository: DailyTargetsRepository {
    private let container: ModelContainer

    public init(store: PersistenceStore) {
        container = store.container
    }

    public func targets(effectiveOn date: Date) async throws -> DailyTargets? {
        var descriptor = FetchDescriptor<DailyTargetsRecord>(
            predicate: #Predicate { $0.effectiveFrom <= date },
            sortBy: [SortDescriptor(\.effectiveFrom, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try ModelContext(container).fetch(descriptor).first?.toDomain()
    }

    public func save(_ targets: DailyTargets) async throws {
        let context = ModelContext(container)
        context.insert(DailyTargetsRecord(targets))
        try context.save()
    }
}
