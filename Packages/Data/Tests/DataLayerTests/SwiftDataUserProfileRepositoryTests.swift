import DataLayer
import Domain
import Foundation
import Testing

@Suite("SwiftDataUserProfileRepository")
struct SwiftDataUserProfileRepositoryTests {
    private let repository: UserProfileRepository

    init() throws {
        repository = try SwiftDataUserProfileRepository(store: .inMemory())
    }

    @Test("There is no profile before onboarding")
    func emptyByDefault() async throws {
        #expect(try await repository.currentProfile() == nil)
    }

    @Test("A saved profile is read back unchanged")
    func roundTrip() async throws {
        let profile = Fixtures.profile()

        try await repository.save(profile)

        #expect(try await repository.currentProfile() == profile)
    }

    @Test("Saving the same profile again replaces it")
    func replacesById() async throws {
        let id = UUID()
        try await repository.save(Fixtures.profile(id: id, goal: .lose))

        try await repository.save(Fixtures.profile(id: id, goal: .maintain))

        #expect(try await repository.currentProfile()?.goal == .maintain)
    }

    @Test("Every goal survives storage", arguments: Goal.allCases)
    func everyGoal(goal: Goal) async throws {
        try await repository.save(Fixtures.profile(goal: goal))

        #expect(try await repository.currentProfile()?.goal == goal)
    }

    @Test("Every obstacle survives storage")
    func everyObstacle() async throws {
        try await repository.save(Fixtures.profile(obstacles: Set(Obstacle.allCases)))

        #expect(try await repository.currentProfile()?.obstacles == Set(Obstacle.allCases))
    }
}
