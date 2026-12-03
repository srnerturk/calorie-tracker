import Foundation

/// Persists logged water.
public protocol WaterEntryRepository: Sendable {
    /// Entries on the calendar day containing `day`, in the user's current time zone.
    func entries(on day: Date) async throws -> [WaterEntry]
    func save(_ entry: WaterEntry) async throws
    func delete(id: WaterEntry.ID) async throws
}
