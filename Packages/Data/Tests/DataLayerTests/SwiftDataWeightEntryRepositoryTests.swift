import DataLayer
import Domain
import Foundation
import Testing

@Suite("SwiftDataWeightEntryRepository")
struct SwiftDataWeightEntryRepositoryTests {
    private let repository: WeightEntryRepository

    init() throws {
        repository = try SwiftDataWeightEntryRepository(store: .inMemory())
    }

    @Test("The latest entry is the one with the most recent date, not the last saved")
    func latestByDate() async throws {
        let newest = Fixtures.weight(81, daysFromReference: 2)
        try await repository.save(newest)
        try await repository.save(Fixtures.weight(82, daysFromReference: 0))

        #expect(try await repository.latestEntry() == newest)
    }

    @Test("Entries in an interval come oldest first and include both ends")
    func entriesInInterval() async throws {
        let entries = [-1.0, 0, 3, 7, 8].map { Fixtures.weight(80, daysFromReference: $0) }
        for entry in entries.reversed() {
            try await repository.save(entry)
        }
        let interval = DateInterval(
            start: Fixtures.date(daysFromReference: 0),
            end: Fixtures.date(daysFromReference: 7)
        )

        #expect(try await repository.entries(in: interval) == Array(entries[1 ... 3]))
    }

    @Test("Saving an entry with an existing id replaces it")
    func replacesById() async throws {
        let id = UUID()
        try await repository.save(Fixtures.weight(82, daysFromReference: 0, id: id))

        try await repository.save(Fixtures.weight(80, daysFromReference: 0, id: id))

        #expect(try await repository.latestEntry()?.weightKg == 80)
        let all = DateInterval(start: .distantPast, end: .distantFuture)
        #expect(try await repository.entries(in: all).count == 1)
    }

    @Test("A deleted entry is gone")
    func delete() async throws {
        let entry = Fixtures.weight(82, daysFromReference: 0)
        try await repository.save(entry)

        try await repository.delete(id: entry.id)

        #expect(try await repository.latestEntry() == nil)
    }

    @Test("Source and Apple Health sample survive storage")
    func healthFieldsRoundTrip() async throws {
        let entry = WeightEntry(
            id: UUID(), date: Fixtures.referenceDate, weightKg: 79.4, source: .appleHealth, healthSampleID: UUID()
        )

        try await repository.save(entry)

        #expect(try await repository.latestEntry() == entry)
    }
}
