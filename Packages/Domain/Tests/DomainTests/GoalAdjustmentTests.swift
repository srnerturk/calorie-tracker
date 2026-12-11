import Domain
import Foundation
import Testing

/// Analysis §6.3.
@Suite("GoalAdjustment")
struct GoalAdjustmentTests {
    private let calendar = Calendar(identifier: .gregorian)
    private let today = Date(timeIntervalSince1970: 1_796_000_000)

    @Test("Pace options and defaults per goal")
    func paceOptions() {
        #expect(GoalAdjustment.paceOptionsKg(for: .lose) == [0.25, 0.5, 0.75, 1.0])
        #expect(GoalAdjustment.defaultPaceKg(for: .lose) == 0.5)
        #expect(GoalAdjustment.paceOptionsKg(for: .gain) == [0.25, 0.5])
        #expect(GoalAdjustment.defaultPaceKg(for: .gain) == 0.25)
        #expect(GoalAdjustment.paceOptionsKg(for: .maintain).isEmpty)
        #expect(GoalAdjustment.defaultPaceKg(for: .maintain) == nil)
    }

    @Test("The daily difference is 1100 kcal per weekly kilogram, below TDEE to lose and above to gain")
    func dailyEnergyDelta() {
        #expect(GoalAdjustment.dailyEnergyDeltaKcal(goal: .lose, weeklyPaceKg: 0.5) == -550)
        #expect(GoalAdjustment.dailyEnergyDeltaKcal(goal: .gain, weeklyPaceKg: 0.25) == 275)
        #expect(GoalAdjustment.dailyEnergyDeltaKcal(goal: .maintain, weeklyPaceKg: nil) == 0)
    }

    @Test("A daily difference converts back to a weekly pace")
    func paceFromDelta() {
        #expect(GoalAdjustment.weeklyPaceKg(forDailyDeltaKcal: 550) == 0.5)
    }

    @Test("The goal date is today plus the weight difference divided by the weekly pace")
    func goalDateInWholeWeeks() {
        let date = GoalAdjustment.estimatedGoalDate(
            currentWeightKg: 82, targetWeightKg: 74, weeklyPaceKg: 0.5, from: today, calendar: calendar
        )

        #expect(date == calendar.date(byAdding: .day, value: 112, to: today))
    }

    @Test("A partial last week rounds up to a whole day")
    func goalDateRoundsUpToWholeDays() {
        // 1 kg at 0.75 kg/week = 9.33 days
        let date = GoalAdjustment.estimatedGoalDate(
            currentWeightKg: 82, targetWeightKg: 81, weeklyPaceKg: 0.75, from: today, calendar: calendar
        )

        #expect(date == calendar.date(byAdding: .day, value: 10, to: today))
    }

    @Test("Gaining uses the absolute difference")
    func goalDateWhenGaining() {
        let date = GoalAdjustment.estimatedGoalDate(
            currentWeightKg: 60, targetWeightKg: 63, weeklyPaceKg: 0.25, from: today, calendar: calendar
        )

        #expect(date == calendar.date(byAdding: .day, value: 84, to: today))
    }

    @Test("Without a positive pace there is no goal date", arguments: [0.0, -0.5])
    func noGoalDateWithoutPace(pace: Double) {
        let date = GoalAdjustment.estimatedGoalDate(
            currentWeightKg: 82, targetWeightKg: 74, weeklyPaceKg: pace, from: today, calendar: calendar
        )

        #expect(date == nil)
    }

    @Test("The target must lie below the current weight to lose and above it to gain")
    func targetDirection() {
        #expect(GoalAdjustment.isTargetWeight(74, consistentWith: .lose, currentWeightKg: 82))
        #expect(!GoalAdjustment.isTargetWeight(82, consistentWith: .lose, currentWeightKg: 82))
        #expect(GoalAdjustment.isTargetWeight(90, consistentWith: .gain, currentWeightKg: 82))
        #expect(!GoalAdjustment.isTargetWeight(82, consistentWith: .gain, currentWeightKg: 82))
        #expect(GoalAdjustment.isTargetWeight(82, consistentWith: .maintain, currentWeightKg: 82))
    }
}
