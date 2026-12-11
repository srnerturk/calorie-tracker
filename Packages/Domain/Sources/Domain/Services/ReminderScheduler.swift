import Foundation

/// Schedules local reminders (analysis §10).
public protocol ReminderScheduler: Sendable {
    /// Replaces any earlier trial reminder.
    func scheduleTrialEndReminder(at date: Date) async throws
}
