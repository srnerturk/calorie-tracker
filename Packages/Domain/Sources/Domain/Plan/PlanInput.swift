import Foundation

/// Everything the plan calculation needs, all present and in metric units.
public struct PlanInput: Equatable, Sendable {
    public var sex: Sex
    public var birthDate: Date
    public var heightCm: Double
    public var currentWeightKg: Double
    public var goal: Goal
    /// `nil` when the goal is ``Goal/maintain``.
    public var targetWeightKg: Double?
    /// `nil` when the goal is ``Goal/maintain``.
    public var weeklyPaceKg: Double?
    public var activityLevel: ActivityLevel

    public init(
        sex: Sex,
        birthDate: Date,
        heightCm: Double,
        currentWeightKg: Double,
        goal: Goal,
        targetWeightKg: Double?,
        weeklyPaceKg: Double?,
        activityLevel: ActivityLevel
    ) {
        self.sex = sex
        self.birthDate = birthDate
        self.heightCm = heightCm
        self.currentWeightKg = currentWeightKg
        self.goal = goal
        self.targetWeightKg = targetWeightKg
        self.weeklyPaceKg = weeklyPaceKg
        self.activityLevel = activityLevel
    }
}
