import Foundation

/// How the goal and weekly pace shift the daily calorie target, and when the target weight is reached
/// (analysis §6.3).
public enum GoalAdjustment {
    /// ≈ 7700 kcal per kg spread over a week. Analysis §6.3.
    private static let dailyKcalPerWeeklyKg = 1100.0
    private static let daysPerWeek = 7.0

    /// Analysis §6.3.
    public static func paceOptionsKg(for goal: Goal) -> [Double] {
        switch goal {
        case .lose: [0.25, 0.5, 0.75, 1.0]
        case .maintain: []
        case .gain: [0.25, 0.5]
        }
    }

    /// Analysis §6.3.
    public static func defaultPaceKg(for goal: Goal) -> Double? {
        switch goal {
        case .lose: 0.5
        case .maintain: nil
        case .gain: 0.25
        }
    }

    /// Calories to add to TDEE: negative to lose, positive to gain, zero to maintain.
    public static func dailyEnergyDeltaKcal(goal: Goal, weeklyPaceKg: Double?) -> Double {
        let magnitude = (weeklyPaceKg ?? 0) * dailyKcalPerWeeklyKg
        switch goal {
        case .lose: return -magnitude
        case .maintain: return 0
        case .gain: return magnitude
        }
    }

    /// The weekly pace a daily calorie difference of this size produces.
    public static func weeklyPaceKg(forDailyDeltaKcal deltaKcal: Double) -> Double {
        abs(deltaKcal) / dailyKcalPerWeeklyKg
    }

    /// `today` plus |current − target| / pace weeks, rounded up to whole days. `nil` without a positive pace.
    public static func estimatedGoalDate(
        currentWeightKg: Double,
        targetWeightKg: Double,
        weeklyPaceKg: Double,
        from today: Date,
        calendar: Calendar
    ) -> Date? {
        guard weeklyPaceKg > 0 else { return nil }
        let weeks = abs(currentWeightKg - targetWeightKg) / weeklyPaceKg
        let days = Int((weeks * daysPerWeek).rounded(.up))
        return calendar.date(byAdding: .day, value: days, to: today)
    }

    /// Losing needs a target below the current weight, gaining one above it.
    public static func isTargetWeight(_ targetKg: Double, consistentWith goal: Goal, currentWeightKg: Double) -> Bool {
        switch goal {
        case .lose: targetKg < currentWeightKg
        case .maintain: true
        case .gain: targetKg > currentWeightKg
        }
    }
}
