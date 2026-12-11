/// Decides what the app opens on launch from the profile, the subscription and the setup progress.
public struct ResolveAppAccess: Sendable {
    private let profiles: UserProfileRepository
    private let subscriptions: SubscriptionService
    private let setupProgress: SetupProgressRepository

    public init(
        profiles: UserProfileRepository,
        subscriptions: SubscriptionService,
        setupProgress: SetupProgressRepository
    ) {
        self.profiles = profiles
        self.subscriptions = subscriptions
        self.setupProgress = setupProgress
    }

    /// Throws only when the profile cannot be read; an unreadable subscription counts as unknown.
    public func callAsFunction() async throws -> AppAccess {
        guard try await profiles.currentProfile() != nil else { return .onboarding }
        let subscription = try? await subscriptions.status()
        let setupDone = await setupProgress.hasCompletedPermissionsSetup()
        return AccessPolicy.access(hasProfile: true, subscription: subscription, hasCompletedSetup: setupDone)
    }
}
