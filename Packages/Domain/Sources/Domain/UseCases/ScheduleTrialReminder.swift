import Foundation

/// Schedules the reminder two days before a free trial is charged (analysis §10), if the user is in one.
public struct ScheduleTrialReminder: Sendable {
    private let subscriptions: SubscriptionService
    private let scheduler: ReminderScheduler
    private let calendar: Calendar
    private let now: @Sendable () -> Date

    public init(
        subscriptions: SubscriptionService,
        scheduler: ReminderScheduler,
        calendar: Calendar = .current,
        now: @escaping @Sendable () -> Date = Date.init
    ) {
        self.subscriptions = subscriptions
        self.scheduler = scheduler
        self.calendar = calendar
        self.now = now
    }

    public func callAsFunction() async throws {
        guard case let .trial(trialEnd) = try await subscriptions.status(),
              let date = TrialReminderPolicy.reminderDate(trialEndsAt: trialEnd, now: now(), calendar: calendar)
        else { return }
        try await scheduler.scheduleTrialEndReminder(at: date)
    }
}
