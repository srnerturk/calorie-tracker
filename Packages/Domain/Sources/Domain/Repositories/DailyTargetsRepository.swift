import Foundation

/// Persists versioned daily targets. Saving never overwrites history; a new plan is a new version.
public protocol DailyTargetsRepository: Sendable {
    /// The version whose `effectiveFrom` is the latest one on or before `date`; `nil` before any plan exists.
    func targets(effectiveOn date: Date) async throws -> DailyTargets?
    func save(_ targets: DailyTargets) async throws
}
