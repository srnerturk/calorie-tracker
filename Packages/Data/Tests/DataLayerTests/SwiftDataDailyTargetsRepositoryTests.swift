import DataLayer
import Domain
import Foundation
import Testing

@Suite("SwiftDataDailyTargetsRepository")
struct SwiftDataDailyTargetsRepositoryTests {
    private let repository: DailyTargetsRepository

    init() throws {
        repository = try SwiftDataDailyTargetsRepository(store: .inMemory())
    }

    @Test("There are no targets before a plan exists")
    func emptyByDefault() async throws {
        #expect(try await repository.targets(effectiveOn: Fixtures.referenceDate) == nil)
    }

    @Test("A saved version is read back unchanged from its effective date on")
    func roundTrip() async throws {
        let targets = Fixtures.targets(calories: 1850, effectiveDaysFromReference: 0)

        try await repository.save(targets)

        #expect(try await repository.targets(effectiveOn: Fixtures.referenceDate) == targets)
        #expect(try await repository.targets(effectiveOn: Fixtures.date(daysFromReference: 30)) == targets)
    }

    @Test("A date before the first version has no targets")
    func beforeFirstVersion() async throws {
        try await repository.save(Fixtures.targets(calories: 1850, effectiveDaysFromReference: 0))

        #expect(try await repository.targets(effectiveOn: Fixtures.date(daysFromReference: -1)) == nil)
    }

    @Test("A new plan adds a version; past dates keep the version that applied then")
    func versionsAreKept() async throws {
        let first = Fixtures.targets(calories: 1850, effectiveDaysFromReference: 0)
        let second = Fixtures.targets(calories: 2000, effectiveDaysFromReference: 10)
        try await repository.save(second)
        try await repository.save(first)

        #expect(try await repository.targets(effectiveOn: Fixtures.date(daysFromReference: 5)) == first)
        #expect(try await repository.targets(effectiveOn: Fixtures.date(daysFromReference: 10)) == second)
    }
}
