/// The store and entitlement provider (RevenueCat in production).
public protocol SubscriptionService: Sendable {
    func status() async throws -> SubscriptionStatus
    /// Paywall packages with prices and this user's trial eligibility.
    func offers() async throws -> [SubscriptionOffer]
    func purchase(_ offer: SubscriptionOffer) async throws -> PurchaseOutcome
    func restore() async throws -> SubscriptionStatus
}
