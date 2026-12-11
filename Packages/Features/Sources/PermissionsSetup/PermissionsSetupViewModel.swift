import Domain
import Observation

/// One-time setup after the first purchase: notifications, then Apple Health (analysis §5.1, screens 17–18).
/// Refusing either never blocks the user (§19).
@MainActor
@Observable
public final class PermissionsSetupViewModel {
    public enum Step: Equatable, Sendable {
        case notifications
        case health
    }

    public private(set) var step: Step = .notifications
    /// The notification screen promises a reminder before the trial is charged (analysis §10).
    public private(set) var mentionsTrialReminder = false
    public private(set) var isRequesting = false

    private let subscriptions: SubscriptionService
    private let notifications: NotificationPermissionService
    private let health: HealthAuthorizationService
    private let scheduleTrialReminder: @Sendable () async throws -> Void
    private let setupProgress: SetupProgressRepository
    private let analytics: AnalyticsTracker
    private let onFinished: @MainActor () -> Void

    /// - Parameter scheduleTrialReminder: usually a ``ScheduleTrialReminder`` use case.
    public init(
        subscriptions: SubscriptionService,
        notifications: NotificationPermissionService,
        health: HealthAuthorizationService,
        scheduleTrialReminder: @escaping @Sendable () async throws -> Void,
        setupProgress: SetupProgressRepository,
        analytics: AnalyticsTracker,
        onFinished: @escaping @MainActor () -> Void
    ) {
        self.subscriptions = subscriptions
        self.notifications = notifications
        self.health = health
        self.scheduleTrialReminder = scheduleTrialReminder
        self.setupProgress = setupProgress
        self.analytics = analytics
        self.onFinished = onFinished
    }

    public func start() async {
        if case .trial = try? await subscriptions.status() {
            mentionsTrialReminder = true
        }
    }

    public func allowNotifications() async {
        isRequesting = true
        let granted = await notifications.requestAuthorization()
        analytics.track(.permissionPrompted(.notifications, granted: granted))
        if granted {
            // A reminder that cannot be scheduled must not stop the setup.
            try? await scheduleTrialReminder()
        }
        isRequesting = false
        await advance()
    }

    public func connectHealth() async {
        isRequesting = true
        await health.requestAuthorization()
        analytics.track(.permissionPrompted(.health, granted: nil))
        isRequesting = false
        await advance()
    }

    /// "Not now" on the current step.
    public func skip() async {
        await advance()
    }

    private func advance() async {
        if step == .notifications, health.isAvailable {
            step = .health
            return
        }
        await setupProgress.markPermissionsSetupCompleted()
        onFinished()
    }
}
