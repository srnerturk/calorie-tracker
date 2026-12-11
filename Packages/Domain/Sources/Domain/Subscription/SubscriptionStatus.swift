import Foundation

/// The user's premium entitlement (analysis §11).
public enum SubscriptionStatus: Equatable, Sendable {
    /// Never subscribed.
    case notSubscribed
    case trial(endsAt: Date)
    /// `renewsAt` is `nil` when the store gives no date.
    case active(renewsAt: Date?)
    /// Had premium before; the app stays readable (analysis §11.2).
    case expired

    public var hasAccess: Bool {
        switch self {
        case .trial, .active: true
        case .notSubscribed, .expired: false
        }
    }
}

/// Result of a purchase attempt. Failures other than the user cancelling are thrown.
public enum PurchaseOutcome: Equatable, Sendable {
    case purchased(SubscriptionStatus)
    case cancelled
}
