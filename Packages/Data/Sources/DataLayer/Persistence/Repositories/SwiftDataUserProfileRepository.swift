import Domain
import Foundation
import SwiftData

/// The single on-device profile. Each call uses its own `ModelContext` inside the actor.
public actor SwiftDataUserProfileRepository: UserProfileRepository {
    private let container: ModelContainer

    public init(store: PersistenceStore) {
        container = store.container
    }

    public func currentProfile() async throws -> UserProfile? {
        var descriptor = FetchDescriptor<UserProfileRecord>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)])
        descriptor.fetchLimit = 1
        return try ModelContext(container).fetch(descriptor).first?.toDomain()
    }

    public func save(_ profile: UserProfile) async throws {
        let context = ModelContext(container)
        let id = profile.id
        if let existing = try context.fetch(FetchDescriptor<UserProfileRecord>(predicate: #Predicate { $0.id == id }))
            .first
        {
            existing.update(from: profile)
        } else {
            context.insert(UserProfileRecord(profile))
        }
        try context.save()
    }
}
