import Domain
import Foundation
@testable import PermissionsSetup
import Testing

/// Analysis §5.1 screens 17–18, §10.
@MainActor
@Suite("PermissionsSetupViewModel")
struct PermissionsSetupViewModelTests {
    @Test("Starts with notifications, mentioning the trial reminder during a trial")
    func startsWithNotifications() async {
        let viewModel = makeViewModel(status: .trial(endsAt: .distantFuture))

        await viewModel.start()

        #expect(viewModel.step == .notifications)
        #expect(viewModel.mentionsTrialReminder)
    }

    @Test("Outside a trial the reminder is not mentioned")
    func noTrialMention() async {
        let viewModel = makeViewModel(status: .active(renewsAt: nil))

        await viewModel.start()

        #expect(!viewModel.mentionsTrialReminder)
    }

    @Test("Allowing notifications schedules the trial reminder and moves on to Apple Health")
    func allowNotifications() async {
        let ports = Ports(notificationsGranted: true)
        let viewModel = makeViewModel(ports: ports)
        await viewModel.start()

        await viewModel.allowNotifications()

        #expect(await ports.scheduledReminders == 1)
        #expect(viewModel.step == .health)
        #expect(ports.analytics.events == [.permissionPrompted(.notifications, granted: true)])
    }

    @Test("Refusing notifications schedules nothing and still moves on")
    func refuseNotifications() async {
        let ports = Ports(notificationsGranted: false)
        let viewModel = makeViewModel(ports: ports)
        await viewModel.start()

        await viewModel.allowNotifications()

        #expect(await ports.scheduledReminders == 0)
        #expect(viewModel.step == .health)
    }

    @Test("Connecting Apple Health finishes the setup and remembers it")
    func connectHealth() async {
        let ports = Ports()
        var finished = false
        let viewModel = makeViewModel(ports: ports, onFinished: { finished = true })
        await viewModel.start()
        await viewModel.skip()

        await viewModel.connectHealth()

        #expect(await ports.healthRequested)
        #expect(await ports.setupCompleted)
        #expect(finished)
        #expect(ports.analytics.events == [.permissionPrompted(.health, granted: nil)])
    }

    @Test("Skipping both finishes the setup without asking")
    func skipBoth() async {
        let ports = Ports()
        var finished = false
        let viewModel = makeViewModel(ports: ports, onFinished: { finished = true })
        await viewModel.start()

        await viewModel.skip()
        await viewModel.skip()

        #expect(finished)
        #expect(await !ports.healthRequested)
        #expect(await ports.setupCompleted)
    }

    @Test("Without Apple Health on the device, notifications are the only step")
    func noHealth() async {
        let ports = Ports(healthAvailable: false)
        var finished = false
        let viewModel = makeViewModel(ports: ports, onFinished: { finished = true })
        await viewModel.start()

        await viewModel.skip()

        #expect(finished)
    }

    private func makeViewModel(
        status: SubscriptionStatus = .trial(endsAt: .distantFuture),
        ports: Ports = Ports(),
        onFinished: @escaping @MainActor () -> Void = {}
    ) -> PermissionsSetupViewModel {
        let subscriptions = StubSubscriptions(status: status)
        return PermissionsSetupViewModel(
            subscriptions: subscriptions,
            notifications: ports,
            health: ports,
            scheduleTrialReminder: { await ports.recordReminder() },
            setupProgress: ports,
            analytics: ports.analytics,
            onFinished: onFinished
        )
    }
}

private struct StubSubscriptions: SubscriptionService {
    let status: SubscriptionStatus

    func status() async throws -> SubscriptionStatus {
        status
    }

    func offers() async throws -> [SubscriptionOffer] {
        []
    }

    func purchase(_: SubscriptionOffer) async throws -> PurchaseOutcome {
        .cancelled
    }

    func restore() async throws -> SubscriptionStatus {
        status
    }
}

private actor Ports: NotificationPermissionService, HealthAuthorizationService, SetupProgressRepository {
    nonisolated let analytics = RecordingAnalytics()
    nonisolated let isAvailable: Bool
    private let notificationsGranted: Bool
    private(set) var scheduledReminders = 0
    private(set) var healthRequested = false
    private(set) var setupCompleted = false

    init(notificationsGranted: Bool = true, healthAvailable: Bool = true) {
        self.notificationsGranted = notificationsGranted
        isAvailable = healthAvailable
    }

    func requestAuthorization() async -> Bool {
        notificationsGranted
    }

    func requestAuthorization() async {
        healthRequested = true
    }

    func recordReminder() {
        scheduledReminders += 1
    }

    func hasCompletedPermissionsSetup() async -> Bool {
        setupCompleted
    }

    func markPermissionsSetupCompleted() async {
        setupCompleted = true
    }
}

final class RecordingAnalytics: AnalyticsTracker, @unchecked Sendable {
    private(set) var events: [AnalyticsEvent] = []

    func track(_ event: AnalyticsEvent) {
        events.append(event)
    }
}
