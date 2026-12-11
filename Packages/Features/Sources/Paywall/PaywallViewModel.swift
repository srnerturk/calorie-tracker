import Domain
import Observation

/// The hard paywall (analysis §11): offers from the store, purchase, restore and their outcomes.
@MainActor
@Observable
public final class PaywallViewModel {
    public enum State: Equatable {
        case loading
        case loaded
        case loadFailed
    }

    public enum Alert: Identifiable, Equatable {
        case purchaseFailed
        case nothingToRestore
        case restoreFailed

        public var id: Self {
            self
        }
    }

    public private(set) var state: State = .loading
    public private(set) var offers: [SubscriptionOffer] = []
    public private(set) var selectedOffer: SubscriptionOffer?
    /// A purchase or restore is in progress; actions are disabled.
    public private(set) var isBusy = false
    public var alert: Alert?

    private let subscriptions: SubscriptionService
    private let analytics: AnalyticsTracker
    private let source: AnalyticsEvent.PaywallSource
    private let onAccessGranted: @MainActor () -> Void
    private var hasRecordedView = false

    public init(
        subscriptions: SubscriptionService,
        analytics: AnalyticsTracker,
        source: AnalyticsEvent.PaywallSource,
        onAccessGranted: @escaping @MainActor () -> Void
    ) {
        self.subscriptions = subscriptions
        self.analytics = analytics
        self.source = source
        self.onAccessGranted = onAccessGranted
    }

    /// Trial milestones for the selected offer; `nil` when it has no trial for this user (analysis §11.1).
    public var timeline: PaywallTimeline? {
        selectedOffer?.freeTrialDays.map(PaywallTimeline.init(freeTrialDays:))
    }

    public func load() async {
        if !hasRecordedView {
            hasRecordedView = true
            analytics.track(.paywallViewed(source: source))
        }
        state = .loading
        do {
            offers = try await subscriptions.offers()
            selectedOffer = SubscriptionOffer.preselected(in: offers)
            state = .loaded
        } catch {
            state = .loadFailed
        }
    }

    public func select(_ offer: SubscriptionOffer) {
        selectedOffer = offer
    }

    public func purchase() async {
        guard let offer = selectedOffer, !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        analytics.track(.paywallPurchaseTapped(productID: offer.productID, hasTrial: offer.freeTrialDays != nil))
        do {
            switch try await subscriptions.purchase(offer) {
            case let .purchased(status):
                analytics.track(isTrial(status) ? .trialStarted(productID: offer.productID)
                    : .subscriptionStarted(productID: offer.productID))
                if status.hasAccess {
                    onAccessGranted()
                }
            case .cancelled:
                break
            }
        } catch {
            analytics.track(.purchaseFailed(productID: offer.productID, error: String(describing: type(of: error))))
            alert = .purchaseFailed
        }
    }

    public func restore() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            let status = try await subscriptions.restore()
            analytics.track(.purchasesRestored(hasAccess: status.hasAccess))
            if status.hasAccess {
                onAccessGranted()
            } else {
                alert = .nothingToRestore
            }
        } catch {
            alert = .restoreFailed
        }
    }

    private func isTrial(_ status: SubscriptionStatus) -> Bool {
        if case .trial = status {
            return true
        }
        return false
    }
}
