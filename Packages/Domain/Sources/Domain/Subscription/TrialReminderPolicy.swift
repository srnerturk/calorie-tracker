import Foundation

/// When to remind about the end of the free trial (analysis §10).
public enum TrialReminderPolicy {
    private static let reminderHour = 10

    /// 10:00 on the day two days before the trial ends; `nil` if that moment is not after `now`.
    public static func reminderDate(trialEndsAt trialEnd: Date, now: Date, calendar: Calendar) -> Date? {
        guard let day = calendar.date(byAdding: .day, value: -PaywallTimeline.reminderLeadDays, to: trialEnd),
              let reminder = calendar.date(bySettingHour: reminderHour, minute: 0, second: 0, of: day),
              reminder > now
        else { return nil }
        return reminder
    }
}
