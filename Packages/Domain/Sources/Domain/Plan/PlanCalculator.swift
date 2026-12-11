import Foundation

/// Builds the personal plan from onboarding answers (analysis §6.1–§6.6).
public struct PlanCalculator: Sendable {
    private static let calorieRounding = 10.0

    private let calendar: Calendar

    public init(calendar: Calendar) {
        self.calendar = calendar
    }

    public func plan(for input: PlanInput, today: Date) -> PersonalPlan {
        let age = OnboardingSafetyRules.age(birthDate: input.birthDate, on: today, calendar: calendar)
        let bmr = EnergyCalculator.basalMetabolicRate(
            sex: input.sex, weightKg: input.currentWeightKg, heightCm: input.heightCm, ageYears: age
        )
        let tdee = EnergyCalculator.totalDailyEnergyExpenditure(
            basalMetabolicRate: bmr, activityLevel: input.activityLevel
        )
        let requested = tdee + GoalAdjustment.dailyEnergyDeltaKcal(goal: input.goal, weeklyPaceKg: input.weeklyPaceKg)
        let floor = Double(MinimumCalorieFloor.calories(for: input.sex))
        let isFloorApplied = requested < floor
        let calories = Int((max(requested, floor) / Self.calorieRounding).rounded() * Self.calorieRounding)
        let pace = effectivePace(input: input, tdee: tdee, floor: floor, isFloorApplied: isFloorApplied)

        return PersonalPlan(
            calories: calories,
            macros: MacroSplit.grams(forCalories: calories, goal: input.goal),
            waterMl: WaterTarget.milliliters(weightKg: input.currentWeightKg, activityLevel: input.activityLevel),
            isCalorieFloorApplied: isFloorApplied,
            effectiveWeeklyPaceKg: pace,
            estimatedGoalDate: goalDate(input: input, pace: pace, today: today)
        )
    }

    /// Analysis §6.4: with the floor in place, the deficit (or surplus) is what remains between TDEE and the floor.
    private func effectivePace(input: PlanInput, tdee: Double, floor: Double, isFloorApplied: Bool) -> Double? {
        guard input.goal != .maintain else { return nil }
        guard isFloorApplied else { return input.weeklyPaceKg }
        let remainingDelta = input.goal == .lose ? tdee - floor : floor - tdee
        return GoalAdjustment.weeklyPaceKg(forDailyDeltaKcal: max(remainingDelta, 0))
    }

    private func goalDate(input: PlanInput, pace: Double?, today: Date) -> Date? {
        guard let pace, let target = input.targetWeightKg else { return nil }
        return GoalAdjustment.estimatedGoalDate(
            currentWeightKg: input.currentWeightKg, targetWeightKg: target, weeklyPaceKg: pace,
            from: today, calendar: calendar
        )
    }
}
