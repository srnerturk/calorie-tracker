import Domain
import Foundation
import Testing

/// Analysis §6: the full plan from onboarding answers.
@Suite("PlanCalculator")
struct PlanCalculatorTests {
    private let calendar = Calendar(identifier: .gregorian)
    private let today = Date(timeIntervalSince1970: 1_796_000_000)
    private var calculator: PlanCalculator {
        PlanCalculator(calendar: calendar)
    }

    @Test("Losing weight: TDEE minus the pace deficit, rounded to 10 kcal, with macros, water and a goal date")
    func losingWeightPlan() {
        // BMR 1767.5 · TDEE ×1.55 = 2739.6 · −550 = 2189.6 → 2190
        let plan = calculator.plan(for: input(goal: .lose, targetWeightKg: 74, weeklyPaceKg: 0.5), today: today)

        #expect(plan.calories == 2190)
        #expect(plan.macros == MacroSplit.grams(forCalories: 2190, goal: .lose))
        #expect(plan.waterMl == 2750)
        #expect(!plan.isCalorieFloorApplied)
        #expect(plan.effectiveWeeklyPaceKg == 0.5)
        #expect(plan.estimatedGoalDate == calendar.date(byAdding: .day, value: 112, to: today))
    }

    @Test("Maintaining: TDEE, no pace and no goal date")
    func maintainingPlan() {
        // 1767.5 × 1.2 = 2121 → 2120
        let plan = calculator.plan(
            for: input(goal: .maintain, targetWeightKg: nil, weeklyPaceKg: nil, activityLevel: .sedentary),
            today: today
        )

        #expect(plan.calories == 2120)
        #expect(plan.macros == MacroSplit.grams(forCalories: 2120, goal: .maintain))
        #expect(plan.effectiveWeeklyPaceKg == nil)
        #expect(plan.estimatedGoalDate == nil)
    }

    @Test("Gaining: TDEE plus the pace surplus")
    func gainingPlan() {
        // 2121 + 275 = 2396 → 2400
        let plan = calculator.plan(
            for: input(goal: .gain, targetWeightKg: 85, weeklyPaceKg: 0.25, activityLevel: .sedentary),
            today: today
        )

        #expect(plan.calories == 2400)
        #expect(plan.estimatedGoalDate == calendar.date(byAdding: .day, value: 84, to: today))
    }

    @Test("Below the floor the target is raised to it and the goal date follows the slower pace it allows")
    func floorSlowsThePace() throws {
        // Woman, 60, 150 cm, 55 kg: BMR 1026.5 · TDEE 1231.8 · −1100 → below 1200
        let plan = calculator.plan(for: floorInput(weightKg: 55, targetWeightKg: 50, birthYearsAgo: 60), today: today)

        #expect(plan.calories == 1200)
        #expect(plan.isCalorieFloorApplied)
        let pace = try #require(plan.effectiveWeeklyPaceKg)
        #expect(abs(pace - 31.8 / 1100) < 0.000_1)
        #expect(plan.estimatedGoalDate == GoalAdjustment.estimatedGoalDate(
            currentWeightKg: 55, targetWeightKg: 50, weeklyPaceKg: pace, from: today, calendar: calendar
        ))
    }

    @Test("When TDEE itself is under the floor there is no deficit left and no goal date")
    func floorAboveExpenditure() {
        // Woman, 70, 150 cm, 45 kg: BMR 876.5 · TDEE 1051.8
        let plan = calculator.plan(for: floorInput(weightKg: 45, targetWeightKg: 42, birthYearsAgo: 70), today: today)

        #expect(plan.calories == 1200)
        #expect(plan.isCalorieFloorApplied)
        #expect(plan.effectiveWeeklyPaceKg == 0)
        #expect(plan.estimatedGoalDate == nil)
    }

    @Test("Age is taken in completed years on the calculation day")
    func ageOnTheCalculationDay() throws {
        let birthDate = try #require(calendar.date(byAdding: DateComponents(year: -34, day: 1), to: today))
        var almost34 = input(goal: .maintain, targetWeightKg: nil, weeklyPaceKg: nil, activityLevel: .sedentary)
        almost34.birthDate = birthDate

        // 33 years: BMR 1772.5 · ×1.2 = 2127 → 2130
        #expect(calculator.plan(for: almost34, today: today).calories == 2130)
    }

    private func input(
        goal: Goal,
        targetWeightKg: Double?,
        weeklyPaceKg: Double?,
        activityLevel: ActivityLevel = .moderatelyActive
    ) -> PlanInput {
        PlanInput(
            sex: .male,
            birthDate: calendar.date(byAdding: .year, value: -34, to: today) ?? today,
            heightCm: 178,
            currentWeightKg: 82,
            goal: goal,
            targetWeightKg: targetWeightKg,
            weeklyPaceKg: weeklyPaceKg,
            activityLevel: activityLevel
        )
    }

    private func floorInput(weightKg: Double, targetWeightKg: Double, birthYearsAgo: Int) -> PlanInput {
        PlanInput(
            sex: .female,
            birthDate: calendar.date(byAdding: .year, value: -birthYearsAgo, to: today) ?? today,
            heightCm: 150,
            currentWeightKg: weightKg,
            goal: .lose,
            targetWeightKg: targetWeightKg,
            weeklyPaceKg: 1.0,
            activityLevel: .sedentary
        )
    }
}
