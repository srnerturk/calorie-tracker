#if DEBUG
    import Domain
    import Foundation
    import SwiftUI

    private struct PreviewPorts: SubscriptionService, NotificationPermissionService, HealthAuthorizationService,
        SetupProgressRepository, AnalyticsTracker
    {
        let isAvailable = true

        func status() async throws -> SubscriptionStatus {
            .trial(endsAt: .now.addingTimeInterval(7 * 86400))
        }

        func offers() async throws -> [SubscriptionOffer] {
            []
        }

        func purchase(_: SubscriptionOffer) async throws -> PurchaseOutcome {
            .cancelled
        }

        func restore() async throws -> SubscriptionStatus {
            .notSubscribed
        }

        func requestAuthorization() async -> Bool {
            true
        }

        func requestAuthorization() async {}
        func hasCompletedPermissionsSetup() async -> Bool {
            false
        }

        func markPermissionsSetupCompleted() async {}
        func track(_: AnalyticsEvent) {}
    }

    @MainActor
    private func setupPreview() -> PermissionsSetupView {
        let ports = PreviewPorts()
        return PermissionsSetupView(viewModel: PermissionsSetupViewModel(
            subscriptions: ports, notifications: ports, health: ports, scheduleTrialReminder: {},
            setupProgress: ports, analytics: ports, onFinished: {}
        ))
    }

    #Preview("Bildirim izni") { setupPreview() }
    #Preview("Bildirim izni · koyu · İngilizce") {
        setupPreview().preferredColorScheme(.dark).environment(\.locale, Locale(identifier: "en"))
    }

    #Preview("Bildirim izni · büyük yazı") { setupPreview().dynamicTypeSize(.accessibility2) }
#endif
