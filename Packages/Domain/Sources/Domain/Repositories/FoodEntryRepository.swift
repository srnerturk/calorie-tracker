import Foundation

/// Persists logged meals.
public protocol FoodEntryRepository: Sendable {
    /// Entries on the calendar day containing `day`, in the user's current time zone.
    func entries(on day: Date) async throws -> [FoodEntry]
    /// Most recent entries first, for quick re-adding (analysis §8.5).
    func recentEntries(limit: Int) async throws -> [FoodEntry]
    /// Inserts a new entry or replaces the one with the same `id`.
    func save(_ entry: FoodEntry) async throws
    func delete(id: FoodEntry.ID) async throws
}
