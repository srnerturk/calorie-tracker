import Domain
import Foundation
import UserNotifications

/// Local notifications for reminders (analysis §10).
public struct LocalReminderScheduler: ReminderScheduler {
    private let calendar: Calendar

    public init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    public func scheduleTrialEndReminder(at date: Date) async throws {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [TrialReminderRequest.identifier])
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification.trialEnd.title", bundle: .module)
        content.body = String(localized: "notification.trialEnd.body", bundle: .module)
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: TrialReminderRequest.triggerComponents(at: date, calendar: calendar), repeats: false
        )
        try await center.add(UNNotificationRequest(
            identifier: TrialReminderRequest.identifier, content: content, trigger: trigger
        ))
    }
}

/// The trial reminder's fixed identifier and trigger, kept apart from UserNotifications for testing.
enum TrialReminderRequest {
    /// Scheduling again replaces the previous reminder.
    static let identifier = "trial-end-reminder"

    static func triggerComponents(at date: Date, calendar: Calendar) -> DateComponents {
        calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
    }
}
