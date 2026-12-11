import Domain
import Foundation
import Testing

/// Analysis §11.
@Suite("Subscription")
struct SubscriptionTests {
    private let date = Date(timeIntervalSince1970: 1_796_000_000)

    @Test("Trial and active subscriptions give access; none and expired do not")
    func access() {
        #expect(SubscriptionStatus.trial(endsAt: date).hasAccess)
        #expect(SubscriptionStatus.active(renewsAt: date).hasAccess)
        #expect(!SubscriptionStatus.notSubscribed.hasAccess)
        #expect(!SubscriptionStatus.expired.hasAccess)
    }

    @Test("A yearly offer shows its price per month")
    func monthlyEquivalent() {
        #expect(SubscriptionOffer.yearly(price: 1199.88).pricePerMonth == 99.99)
        #expect(SubscriptionOffer.weekly(price: 89.99).pricePerMonth == nil)
    }

    @Test("The yearly offer is preselected (analysis §11.1)")
    func yearlyPreselected() {
        let offers = [SubscriptionOffer.weekly(price: 89.99), .yearly(price: 899.99)]

        #expect(SubscriptionOffer.preselected(in: offers)?.period == .year)
    }

    @Test("Without a yearly offer the first one is preselected")
    func firstWhenNoYearly() {
        #expect(SubscriptionOffer.preselected(in: [.weekly(price: 89.99)])?.period == .week)
        #expect(SubscriptionOffer.preselected(in: []) == nil)
    }
}

/// Analysis §11.1: "Today → day (trial − 2) reminder → last trial day charge".
@Suite("PaywallTimeline")
struct PaywallTimelineTests {
    @Test("A 7-day trial reminds on day 5 and charges on day 7")
    func sevenDayTrial() {
        #expect(PaywallTimeline(freeTrialDays: 7) == PaywallTimeline(reminderDay: 5, chargeDay: 7))
    }

    @Test("A trial too short for a reminder two days ahead has no reminder day")
    func shortTrial() {
        #expect(PaywallTimeline(freeTrialDays: 2) == PaywallTimeline(reminderDay: nil, chargeDay: 2))
    }
}

/// Analysis §10: the day two days before the trial ends, at 10:00.
@Suite("TrialReminderPolicy")
struct TrialReminderPolicyTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul") ?? .gmt
        return calendar
    }()

    @Test("Two days before the trial ends, at 10:00 local time")
    func reminderDate() throws {
        let trialEnd = try date(2026, 12, 18, hour: 21)
        let purchase = try date(2026, 12, 11, hour: 21)

        let reminder = TrialReminderPolicy.reminderDate(trialEndsAt: trialEnd, now: purchase, calendar: calendar)

        #expect(try reminder == date(2026, 12, 16, hour: 10))
    }

    @Test("No reminder when that moment has already passed")
    func pastReminder() throws {
        let trialEnd = try date(2026, 12, 18, hour: 21)

        let reminder = try TrialReminderPolicy.reminderDate(
            trialEndsAt: trialEnd, now: date(2026, 12, 16, hour: 11), calendar: calendar
        )

        #expect(reminder == nil)
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)))
    }
}

/// What the app opens on launch (analysis §5.1 notes, §11.2).
@Suite("AccessPolicy")
struct AccessPolicyTests {
    private let trial = SubscriptionStatus.trial(endsAt: Date(timeIntervalSince1970: 0))

    @Test("Without a profile, onboarding comes first whatever the subscription")
    func onboardingFirst() {
        #expect(AccessPolicy.access(hasProfile: false, subscription: trial, hasCompletedSetup: true) == .onboarding)
    }

    @Test("A profile without a subscription goes to the paywall")
    func paywall() {
        #expect(AccessPolicy
            .access(hasProfile: true, subscription: .notSubscribed, hasCompletedSetup: false) == .paywall)
    }

    @Test("After the first purchase, permission setup runs once before the app")
    func setupThenApp() {
        #expect(AccessPolicy
            .access(hasProfile: true, subscription: trial, hasCompletedSetup: false) == .permissionsSetup)
        #expect(AccessPolicy.access(hasProfile: true, subscription: trial, hasCompletedSetup: true) == .full)
    }

    @Test("An expired subscription opens the app read-only (analysis §11.2)")
    func expiredReadOnly() {
        #expect(AccessPolicy.access(hasProfile: true, subscription: .expired, hasCompletedSetup: true) == .readOnly)
    }

    @Test("An unknown subscription opens the app read-only rather than locking the user out")
    func unknownReadOnly() {
        #expect(AccessPolicy.access(hasProfile: true, subscription: nil, hasCompletedSetup: false) == .readOnly)
    }
}

extension SubscriptionOffer {
    static func yearly(price: Decimal, trialDays: Int? = 7) -> SubscriptionOffer {
        SubscriptionOffer(
            id: "yearly", productID: "premium.yearly", period: .year, price: price, currencyCode: "TRY",
            displayPrice: "₺\(price)", freeTrialDays: trialDays
        )
    }

    static func weekly(price: Decimal) -> SubscriptionOffer {
        SubscriptionOffer(
            id: "weekly", productID: "premium.weekly", period: .week, price: price, currencyCode: "TRY",
            displayPrice: "₺\(price)", freeTrialDays: nil
        )
    }
}
