import Domain
import Observation

/// Decides what the app shows on launch: onboarding until a profile exists, then the app.
@MainActor
@Observable
public final class LaunchViewModel {
    public enum State: Equatable {
        case loading
        case onboarding
        case app
        /// The stored profile could not be read; restarting onboarding would hide the user's data.
        case failed
    }

    public private(set) var state: State = .loading

    private let profiles: UserProfileRepository

    public init(profiles: UserProfileRepository) {
        self.profiles = profiles
    }

    public func load() async {
        do {
            state = try await profiles.currentProfile() == nil ? .onboarding : .app
        } catch {
            state = .failed
        }
    }

    public func onboardingFinished() {
        state = .app
    }
}
