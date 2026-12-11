/// The trial timeline on the paywall: today, the reminder day, the charge day (analysis §11.1, §10).
public struct PaywallTimeline: Equatable, Sendable {
    /// The reminder goes out this many days before the charge.
    static let reminderLeadDays = 2

    /// 1-based day of the trial; `nil` when the trial is too short for a reminder.
    public let reminderDay: Int?
    /// 1-based day the subscription starts charging.
    public let chargeDay: Int

    public init(reminderDay: Int?, chargeDay: Int) {
        self.reminderDay = reminderDay
        self.chargeDay = chargeDay
    }

    public init(freeTrialDays: Int) {
        let reminder = freeTrialDays - Self.reminderLeadDays
        self.init(reminderDay: reminder >= 1 ? reminder : nil, chargeDay: freeTrialDays)
    }
}
