import Domain
import Foundation

/// Debug stand-in for the store: Turkish-lira prices, a 7-day yearly trial, purchases that succeed after a
/// short delay. Nothing is charged.
public actor MockSubscriptionService: SubscriptionService {
    private static let delay = Duration.seconds(1)
    private static let trialDays = 7

    private var current: SubscriptionStatus = .notSubscribed
    private var hasUsedTrial = false

    public init() {}

    public func status() async throws -> SubscriptionStatus {
        current
    }

    public func offers() async throws -> [SubscriptionOffer] {
        try await Task.sleep(for: Self.delay)
        return [
            SubscriptionOffer(
                id: "$rc_annual", productID: "premium.yearly", period: .year, price: 899.99, currencyCode: "TRY",
                displayPrice: "₺899,99", freeTrialDays: hasUsedTrial ? nil : Self.trialDays
            ),
            SubscriptionOffer(
                id: "$rc_weekly", productID: "premium.weekly", period: .week, price: 89.99, currencyCode: "TRY",
                displayPrice: "₺89,99", freeTrialDays: nil
            ),
        ]
    }

    public func purchase(_ offer: SubscriptionOffer) async throws -> PurchaseOutcome {
        try await Task.sleep(for: Self.delay)
        let now = Date()
        if let trialDays = offer.freeTrialDays {
            hasUsedTrial = true
            current = .trial(endsAt: now.addingTimeInterval(TimeInterval(trialDays) * 86400))
        } else {
            current = .active(renewsAt: now.addingTimeInterval(offer.period == .year ? 365 * 86400 : 7 * 86400))
        }
        return .purchased(current)
    }

    public func restore() async throws -> SubscriptionStatus {
        try await Task.sleep(for: Self.delay)
        return current
    }
}
