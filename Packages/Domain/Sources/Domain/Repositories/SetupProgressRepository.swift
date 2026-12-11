/// Remembers that the one-time permission setup after the first purchase has been shown.
public protocol SetupProgressRepository: Sendable {
    func hasCompletedPermissionsSetup() async -> Bool
    func markPermissionsSetupCompleted() async
}
