import Domain
import Foundation

/// Remembers that the post-purchase permission setup was shown. Holds a suite name: `UserDefaults` is not `Sendable`.
public struct UserDefaultsSetupProgressRepository: SetupProgressRepository {
    private let suiteName: String?
    private let key = "setup.permissionsCompleted"

    /// `suiteName` `nil` uses the app's standard defaults.
    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    private var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    public func hasCompletedPermissionsSetup() async -> Bool {
        defaults.bool(forKey: key)
    }

    public func markPermissionsSetupCompleted() async {
        defaults.set(true, forKey: key)
    }
}
