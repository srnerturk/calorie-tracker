import Foundation

/// The calculated daily targets plus what the plan result screen shows about reaching the goal.
public struct PersonalPlan: Equatable, Sendable {
    public let calories: Int
    public let macros: MacroTargets
    public let waterMl: Int
    /// The chosen pace would have put calories under the minimum floor, so the floor was used (analysis §6.4).
    public let isCalorieFloorApplied: Bool
    /// The pace the calorie target actually produces: the chosen pace, or slower when the floor applies.
    /// `nil` when maintaining.
    public let effectiveWeeklyPaceKg: Double?
    /// `nil` when maintaining or when the floor leaves no deficit.
    public let estimatedGoalDate: Date?

    public init(
        calories: Int,
        macros: MacroTargets,
        waterMl: Int,
        isCalorieFloorApplied: Bool,
        effectiveWeeklyPaceKg: Double?,
        estimatedGoalDate: Date?
    ) {
        self.calories = calories
        self.macros = macros
        self.waterMl = waterMl
        self.isCalorieFloorApplied = isCalorieFloorApplied
        self.effectiveWeeklyPaceKg = effectiveWeeklyPaceKg
        self.estimatedGoalDate = estimatedGoalDate
    }
}
