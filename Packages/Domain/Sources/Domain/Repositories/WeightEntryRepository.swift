import Foundation

/// Persists body-weight measurements.
public protocol WeightEntryRepository: Sendable {
    /// The most recent measurement, i.e. the user's current weight; `nil` before any entry exists.
    func latestEntry() async throws -> WeightEntry?
    /// Entries whose date falls in `interval`, oldest first, for the weight chart (analysis §9.2).
    func entries(in interval: DateInterval) async throws -> [WeightEntry]
    /// Inserts a new entry or replaces the one with the same `id`.
    func save(_ entry: WeightEntry) async throws
    func delete(id: WeightEntry.ID) async throws
}
