/// What the app opens on launch.
public enum AppAccess: Equatable, Sendable {
    case onboarding
    case paywall
    /// Notification and Apple Health permissions, once after the first purchase (analysis §5.1, screens 17–18).
    case permissionsSetup
    case full
    /// Everything is readable; adding opens the paywall (analysis §11.2).
    case readOnly
}

/// Analysis §5.1 notes and §11.2.
public enum AccessPolicy {
    /// - Parameter subscription: `nil` when it could not be read; the user is then not locked out.
    public static func access(
        hasProfile: Bool,
        subscription: SubscriptionStatus?,
        hasCompletedSetup: Bool
    ) -> AppAccess {
        guard hasProfile else { return .onboarding }
        switch subscription {
        case .trial, .active: return hasCompletedSetup ? .full : .permissionsSetup
        case .notSubscribed: return .paywall
        case .expired, nil: return .readOnly
        }
    }
}
