#if DEBUG
    import Domain
    import Foundation
    import SwiftUI

    private struct PreviewStore: SubscriptionService {
        let trialDays: Int?

        func status() async throws -> SubscriptionStatus {
            .notSubscribed
        }

        func offers() async throws -> [SubscriptionOffer] {
            [
                SubscriptionOffer(
                    id: "$rc_annual", productID: "premium.yearly", period: .year, price: 899.99,
                    currencyCode: "TRY", displayPrice: "₺899,99", freeTrialDays: trialDays
                ),
                SubscriptionOffer(
                    id: "$rc_weekly", productID: "premium.weekly", period: .week, price: 89.99,
                    currencyCode: "TRY", displayPrice: "₺89,99", freeTrialDays: nil
                ),
            ]
        }

        func purchase(_: SubscriptionOffer) async throws -> PurchaseOutcome {
            .cancelled
        }

        func restore() async throws -> SubscriptionStatus {
            .notSubscribed
        }
    }

    private struct PreviewAnalytics: AnalyticsTracker {
        func track(_: AnalyticsEvent) {}
    }

    @MainActor
    private func paywallPreview(trialDays: Int? = 7) -> PaywallView {
        PaywallView(
            viewModel: PaywallViewModel(
                subscriptions: PreviewStore(trialDays: trialDays), analytics: PreviewAnalytics(),
                source: .onboarding, onAccessGranted: {}
            ),
            links: PaywallLinks(terms: URL(filePath: "/"), privacy: URL(filePath: "/"))
        )
    }

    #Preview("Paywall") { paywallPreview() }
    #Preview("Paywall · koyu") { paywallPreview().preferredColorScheme(.dark) }
    #Preview("Paywall · deneme hakkı yok") { paywallPreview(trialDays: nil) }
    #Preview("Paywall · İngilizce · büyük yazı") {
        paywallPreview().environment(\.locale, Locale(identifier: "en")).dynamicTypeSize(.accessibility2)
    }
#endif
