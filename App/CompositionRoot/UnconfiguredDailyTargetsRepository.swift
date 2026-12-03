import Domain
import Foundation

/// Stand-in until the Data layer provides a SwiftData-backed repository: there is never a plan,
/// and saving fails loudly instead of silently dropping data.
struct UnconfiguredDailyTargetsRepository: DailyTargetsRepository {
    struct NotConfigured: Error {}

    func targets(effectiveOn _: Date) async throws -> DailyTargets? {
        nil
    }

    func save(_: DailyTargets) async throws {
        throw NotConfigured()
    }
}
