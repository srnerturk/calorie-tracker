import Domain
import Foundation
@testable import Paywall
import Testing

@MainActor
@Suite("PaywallViewModel")
struct PaywallViewModelTests {
    @Test("Loading shows the offers with the yearly one selected and records the view")
    func load() async {
        let analytics = RecordingAnalytics()
        let viewModel = makeViewModel(analytics: analytics)

        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.offers.map(\.period) == [.year, .week])
        #expect(viewModel.selectedOffer?.period == .year)
        #expect(analytics.events == [.paywallViewed(source: .onboarding)])
    }

    @Test("Offers that cannot be loaded show a retryable failure")
    func loadFailure() async {
        let viewModel = makeViewModel(store: StubStore(offersFail: true))

        await viewModel.load()

        #expect(viewModel.state == .loadFailed)
    }

    @Test("The trial timeline follows the selected offer and disappears without a trial")
    func timeline() async {
        let viewModel = makeViewModel()
        await viewModel.load()
        #expect(viewModel.timeline == PaywallTimeline(reminderDay: 5, chargeDay: 7))

        viewModel.select(.weekly)

        #expect(viewModel.timeline == nil)
    }

    @Test("A trial purchase grants access and records the trial start")
    func purchaseTrial() async {
        let analytics = RecordingAnalytics()
        var granted = false
        let viewModel = makeViewModel(analytics: analytics, onAccessGranted: { granted = true })
        await viewModel.load()

        await viewModel.purchase()

        #expect(granted)
        #expect(analytics.events.suffix(2) == [
            .paywallPurchaseTapped(productID: "premium.yearly", hasTrial: true),
            .trialStarted(productID: "premium.yearly"),
        ])
    }

    @Test("A paid purchase records the subscription start")
    func purchasePaid() async {
        let analytics = RecordingAnalytics()
        let viewModel = makeViewModel(
            store: StubStore(purchase: .success(.purchased(.active(renewsAt: nil)))), analytics: analytics
        )
        await viewModel.load()
        viewModel.select(.weekly)

        await viewModel.purchase()

        #expect(analytics.events.last == .subscriptionStarted(productID: "premium.weekly"))
    }

    @Test("Cancelling the purchase sheet changes nothing and is not a failure")
    func purchaseCancelled() async {
        let analytics = RecordingAnalytics()
        var granted = false
        let viewModel = makeViewModel(
            store: StubStore(purchase: .success(.cancelled)), analytics: analytics, onAccessGranted: { granted = true }
        )
        await viewModel.load()

        await viewModel.purchase()

        #expect(!granted)
        #expect(viewModel.alert == nil)
        #expect(!viewModel.isBusy)
    }

    @Test("A failed purchase shows an alert and records the failure")
    func purchaseFailed() async {
        let analytics = RecordingAnalytics()
        let viewModel = makeViewModel(store: StubStore(purchase: .failure(StubError())), analytics: analytics)
        await viewModel.load()

        await viewModel.purchase()

        #expect(viewModel.alert == .purchaseFailed)
        #expect(analytics.events.last == .purchaseFailed(productID: "premium.yearly", error: "StubError"))
    }

    @Test("Restoring an active subscription grants access")
    func restoreActive() async {
        var granted = false
        let viewModel = makeViewModel(
            store: StubStore(restore: .success(.active(renewsAt: nil))), onAccessGranted: { granted = true }
        )

        await viewModel.restore()

        #expect(granted)
    }

    @Test("Restoring with nothing to restore says so")
    func restoreNothing() async {
        let analytics = RecordingAnalytics()
        let viewModel = makeViewModel(store: StubStore(restore: .success(.expired)), analytics: analytics)

        await viewModel.restore()

        #expect(viewModel.alert == .nothingToRestore)
        #expect(analytics.events == [.purchasesRestored(hasAccess: false)])
    }

    @Test("A failed restore shows an alert")
    func restoreFailed() async {
        let viewModel = makeViewModel(store: StubStore(restore: .failure(StubError())))

        await viewModel.restore()

        #expect(viewModel.alert == .restoreFailed)
    }

    private func makeViewModel(
        store: StubStore = StubStore(),
        analytics: RecordingAnalytics = RecordingAnalytics(),
        onAccessGranted: @escaping @MainActor () -> Void = {}
    ) -> PaywallViewModel {
        PaywallViewModel(
            subscriptions: store, analytics: analytics, source: .onboarding, onAccessGranted: onAccessGranted
        )
    }
}

private struct StubError: Error {}

extension SubscriptionOffer {
    static let yearly = SubscriptionOffer(
        id: "$rc_annual", productID: "premium.yearly", period: .year, price: 899.99, currencyCode: "TRY",
        displayPrice: "₺899,99", freeTrialDays: 7
    )
    static let weekly = SubscriptionOffer(
        id: "$rc_weekly", productID: "premium.weekly", period: .week, price: 89.99, currencyCode: "TRY",
        displayPrice: "₺89,99", freeTrialDays: nil
    )
}

private struct StubStore: SubscriptionService {
    var offersFail = false
    var purchase: Result<PurchaseOutcome, Error> = .success(.purchased(.trial(endsAt: .distantFuture)))
    var restore: Result<SubscriptionStatus, Error> = .success(.notSubscribed)

    func status() async throws -> SubscriptionStatus {
        .notSubscribed
    }

    func offers() async throws -> [SubscriptionOffer] {
        if offersFail {
            throw StubError()
        }
        return [.weekly, .yearly].sorted { lhs, _ in lhs.period == .year }
    }

    func purchase(_: SubscriptionOffer) async throws -> PurchaseOutcome {
        try purchase.get()
    }

    func restore() async throws -> SubscriptionStatus {
        try restore.get()
    }
}

final class RecordingAnalytics: AnalyticsTracker, @unchecked Sendable {
    private(set) var events: [AnalyticsEvent] = []

    func track(_ event: AnalyticsEvent) {
        events.append(event)
    }
}
