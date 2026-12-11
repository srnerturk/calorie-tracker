@testable import DataLayer
import Domain
import Foundation
import Testing

/// RevenueCat data → Domain, through plain snapshots (SDK objects cannot be built in tests).
@Suite("SubscriptionMapping")
struct SubscriptionMappingTests {
    private let date = Date(timeIntervalSince1970: 1_796_000_000)

    @Test("No premium entitlement ever means not subscribed")
    func neverSubscribed() {
        #expect(SubscriptionMapping.status(premium: nil) == .notSubscribed)
    }

    @Test("An active trial reports its end date")
    func trial() {
        let premium = EntitlementSnapshot(isActive: true, isTrial: true, expirationDate: date)

        #expect(SubscriptionMapping.status(premium: premium) == .trial(endsAt: date))
    }

    @Test("An active paid subscription reports its renewal date")
    func active() {
        let premium = EntitlementSnapshot(isActive: true, isTrial: false, expirationDate: date)

        #expect(SubscriptionMapping.status(premium: premium) == .active(renewsAt: date))
    }

    @Test("A trial without an end date counts as active")
    func trialWithoutDate() {
        let premium = EntitlementSnapshot(isActive: true, isTrial: true, expirationDate: nil)

        #expect(SubscriptionMapping.status(premium: premium) == .active(renewsAt: nil))
    }

    @Test("An entitlement that is no longer active has expired")
    func expired() {
        let premium = EntitlementSnapshot(isActive: false, isTrial: false, expirationDate: date)

        #expect(SubscriptionMapping.status(premium: premium) == .expired)
    }

    @Test("Yearly and weekly packages become offers; others are left out")
    func packageKinds() {
        #expect(SubscriptionMapping.offer(.sample(kind: .annual))?.period == .year)
        #expect(SubscriptionMapping.offer(.sample(kind: .weekly))?.period == .week)
        #expect(SubscriptionMapping.offer(.sample(kind: .other)) == nil)
    }

    @Test("Store fields carry over unchanged")
    func storeFields() {
        let offer = SubscriptionMapping.offer(.sample(kind: .annual))

        #expect(offer == SubscriptionOffer(
            id: "$rc_annual", productID: "premium.annual", period: .year, price: 899.99, currencyCode: "TRY",
            displayPrice: "₺899,99", freeTrialDays: 7
        ))
    }

    @Test("A free trial counts only while the user is eligible for it")
    func trialEligibility() {
        #expect(SubscriptionMapping.offer(.sample(kind: .annual, eligible: false))?.freeTrialDays == nil)
    }

    @Test(
        "Trial periods convert to days",
        arguments: [(1, TrialPeriodUnit.week, 7), (3, .day, 3), (1, .month, 30), (2, .week, 14)]
    )
    func trialDays(value: Int, unit: TrialPeriodUnit, days: Int) {
        #expect(SubscriptionMapping.days(value: value, unit: unit) == days)
    }
}

private extension PackageSnapshot {
    static func sample(kind: Kind, eligible: Bool = true) -> PackageSnapshot {
        PackageSnapshot(
            id: kind == .annual ? "$rc_annual" : "$rc_weekly",
            productID: kind == .annual ? "premium.annual" : "premium.weekly",
            kind: kind,
            price: 899.99,
            currencyCode: "TRY",
            displayPrice: "₺899,99",
            freeTrial: TrialPeriod(value: 1, unit: .week),
            isEligibleForTrial: eligible
        )
    }
}
