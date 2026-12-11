import Domain
import Foundation
import SwiftData

public actor SwiftDataWeightEntryRepository: WeightEntryRepository {
    private let container: ModelContainer

    public init(store: PersistenceStore) {
        container = store.container
    }

    public func latestEntry() async throws -> WeightEntry? {
        var descriptor = FetchDescriptor<WeightEntryRecord>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        descriptor.fetchLimit = 1
        return try ModelContext(container).fetch(descriptor).first?.toDomain()
    }

    public func entries(in interval: DateInterval) async throws -> [WeightEntry] {
        let start = interval.start
        let end = interval.end
        let descriptor = FetchDescriptor<WeightEntryRecord>(
            predicate: #Predicate { $0.date >= start && $0.date <= end },
            sortBy: [SortDescriptor(\.date)]
        )
        return try ModelContext(container).fetch(descriptor).map { try $0.toDomain() }
    }

    public func save(_ entry: WeightEntry) async throws {
        let context = ModelContext(container)
        if let existing = try record(id: entry.id, in: context) {
            existing.update(from: entry)
        } else {
            context.insert(WeightEntryRecord(entry))
        }
        try context.save()
    }

    public func delete(id: WeightEntry.ID) async throws {
        let context = ModelContext(container)
        if let existing = try record(id: id, in: context) {
            context.delete(existing)
            try context.save()
        }
    }

    private func record(id: UUID, in context: ModelContext) throws -> WeightEntryRecord? {
        try context.fetch(FetchDescriptor<WeightEntryRecord>(predicate: #Predicate { $0.id == id })).first
    }
}
