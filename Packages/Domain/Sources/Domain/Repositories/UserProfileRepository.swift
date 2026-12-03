/// Persists the single on-device user profile.
public protocol UserProfileRepository: Sendable {
    /// `nil` until onboarding has produced a profile.
    func currentProfile() async throws -> UserProfile?
    func save(_ profile: UserProfile) async throws
}
