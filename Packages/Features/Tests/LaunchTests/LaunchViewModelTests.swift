import Domain
import Foundation
@testable import Launch
import Testing

@MainActor
@Suite("LaunchViewModel")
struct LaunchViewModelTests {
    @Test("Starts by loading")
    func startsLoading() {
        #expect(LaunchViewModel(profiles: StubProfiles(profile: nil)).state == .loading)
    }

    @Test("Without a profile the user goes through onboarding")
    func needsOnboarding() async {
        let viewModel = LaunchViewModel(profiles: StubProfiles(profile: nil))

        await viewModel.load()

        #expect(viewModel.state == .onboarding)
    }

    @Test("With a profile the app opens")
    func opensApp() async {
        let viewModel = LaunchViewModel(profiles: StubProfiles(profile: .sample))

        await viewModel.load()

        #expect(viewModel.state == .app)
    }

    @Test("A profile that cannot be read shows a failure instead of restarting onboarding")
    func failure() async {
        let viewModel = LaunchViewModel(profiles: StubProfiles(failure: true))

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test("Finishing onboarding opens the app")
    func onboardingFinished() async {
        let viewModel = LaunchViewModel(profiles: StubProfiles(profile: nil))
        await viewModel.load()

        viewModel.onboardingFinished()

        #expect(viewModel.state == .app)
    }
}

private struct StubProfiles: UserProfileRepository {
    struct Failure: Error {}

    var profile: UserProfile?
    var failure = false

    func currentProfile() async throws -> UserProfile? {
        if failure {
            throw Failure()
        }
        return profile
    }

    func save(_: UserProfile) async throws {}
}

private extension UserProfile {
    static let sample = UserProfile(
        id: UUID(), sex: .female, birthDate: Date(timeIntervalSince1970: 0), heightCm: 165, unitSystem: .metric,
        goal: .maintain, targetWeightKg: nil, weeklyPaceKg: nil, activityLevel: .sedentary,
        exerciseFrequency: .none, dietPreference: .standard, obstacles: [],
        createdAt: Date(timeIntervalSince1970: 0), updatedAt: Date(timeIntervalSince1970: 0)
    )
}
