import DataLayer
import Domain
import Foundation
import Launch
import Onboarding
import Paywall
import PermissionsSetup
import Placeholder

/// The single composition root: builds every concrete dependency and hands features their view models.
/// Only this target knows which implementation backs each Domain protocol.
@MainActor
final class AppContainer {
    let configuration: AppConfiguration

    private let profiles: UserProfileRepository
    private let weights: WeightEntryRepository
    private let dailyTargets: DailyTargetsRepository
    private let onboardingDrafts: OnboardingDraftRepository
    private let subscriptions: SubscriptionService
    private let setupProgress: SetupProgressRepository
    private let notifications: NotificationPermissionService
    private let reminders: ReminderScheduler
    private let health: HealthAuthorizationService
    private let analytics: AnalyticsTracker

    /// Throws when the on-device database cannot be opened or the configuration is incomplete.
    init(bundle: Bundle = .main) throws {
        configuration = try AppConfiguration(bundle: bundle)
        let store = try PersistenceStore.onDevice()
        profiles = SwiftDataUserProfileRepository(store: store)
        weights = SwiftDataWeightEntryRepository(store: store)
        dailyTargets = SwiftDataDailyTargetsRepository(store: store)
        onboardingDrafts = UserDefaultsOnboardingDraftRepository()
        setupProgress = UserDefaultsSetupProgressRepository()
        notifications = UserNotificationPermissionService()
        reminders = LocalReminderScheduler()
        health = HealthKitAuthorizationService()
        analytics = LoggingAnalyticsTracker()
        #if USE_MOCK_SERVICES
            subscriptions = MockSubscriptionService()
        #else
            guard !configuration.revenueCatAPIKey.isEmpty else {
                throw AppConfiguration.Failure.missing("RevenueCatPublicAPIKey")
            }
            try RevenueCatSubscriptionService.configure(
                apiKey: configuration.revenueCatAPIKey, appUserID: InstallationID.current()
            )
            subscriptions = RevenueCatSubscriptionService()
        #endif
    }

    func makeLaunchViewModel() -> LaunchViewModel {
        let resolve = ResolveAppAccess(profiles: profiles, subscriptions: subscriptions, setupProgress: setupProgress)
        return LaunchViewModel(resolveAccess: { try await resolve() })
    }

    func makeOnboardingViewModel(onFinished: @escaping @MainActor () -> Void) -> OnboardingViewModel {
        OnboardingViewModel(
            drafts: onboardingDrafts,
            completeOnboarding: CompleteOnboarding(
                profiles: profiles, weights: weights, targets: dailyTargets, drafts: onboardingDrafts
            ),
            analytics: analytics,
            onFinished: onFinished
        )
    }

    func makePaywallViewModel(onAccessGranted: @escaping @MainActor () -> Void) -> PaywallViewModel {
        PaywallViewModel(
            subscriptions: subscriptions, analytics: analytics, source: .onboarding, onAccessGranted: onAccessGranted
        )
    }

    var paywallLinks: PaywallLinks {
        PaywallLinks(terms: configuration.termsURL, privacy: configuration.privacyURL)
    }

    func makePermissionsSetupViewModel(onFinished: @escaping @MainActor () -> Void) -> PermissionsSetupViewModel {
        let scheduleReminder = ScheduleTrialReminder(subscriptions: subscriptions, scheduler: reminders)
        return PermissionsSetupViewModel(
            subscriptions: subscriptions,
            notifications: notifications,
            health: health,
            scheduleTrialReminder: { try await scheduleReminder() },
            setupProgress: setupProgress,
            analytics: analytics,
            onFinished: onFinished
        )
    }

    func makePlaceholderViewModel() -> PlaceholderViewModel {
        PlaceholderViewModel(targetsRepository: dailyTargets)
    }
}
