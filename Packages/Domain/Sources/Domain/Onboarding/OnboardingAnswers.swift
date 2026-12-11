import Foundation

/// Answers collected so far, in metric units. Every question is optional until answered.
public struct OnboardingAnswers: Equatable, Sendable {
    public private(set) var goal: Goal?
    public var sex: Sex?
    public var birthDate: Date?
    public var heightCm: Double?
    public var currentWeightKg: Double?
    public var targetWeightKg: Double?
    public var weeklyPaceKg: Double?
    public var activityLevel: ActivityLevel?
    public var exerciseFrequency: ExerciseFrequency?
    public var dietPreference: DietPreference?
    public var obstacles: Set<Obstacle> = []
    /// How measurements are shown; storage stays metric.
    public var unitSystem: UnitSystem = .metric

    public init() {}

    /// A different goal invalidates the target weight and pace; the pace starts at the goal's default.
    public mutating func selectGoal(_ newGoal: Goal) {
        guard newGoal != goal else { return }
        goal = newGoal
        targetWeightKg = nil
        weeklyPaceKg = GoalAdjustment.defaultPaceKg(for: newGoal)
    }

    /// `nil` until every answer the plan needs is present.
    public var planInput: PlanInput? {
        guard let goal, let sex, let birthDate, let heightCm, let currentWeightKg, let activityLevel else {
            return nil
        }
        let changesWeight = goal != .maintain
        if changesWeight, targetWeightKg == nil || weeklyPaceKg == nil {
            return nil
        }
        return PlanInput(
            sex: sex,
            birthDate: birthDate,
            heightCm: heightCm,
            currentWeightKg: currentWeightKg,
            goal: goal,
            targetWeightKg: changesWeight ? targetWeightKg : nil,
            weeklyPaceKg: changesWeight ? weeklyPaceKg : nil,
            activityLevel: activityLevel
        )
    }
}

public extension OnboardingAnswers {
    /// Restores answers saved in a draft, including the goal.
    init(
        goal: Goal?,
        sex: Sex?,
        birthDate: Date?,
        heightCm: Double?,
        currentWeightKg: Double?,
        targetWeightKg: Double?,
        weeklyPaceKg: Double?,
        activityLevel: ActivityLevel?,
        exerciseFrequency: ExerciseFrequency?,
        dietPreference: DietPreference?,
        obstacles: Set<Obstacle>,
        unitSystem: UnitSystem
    ) {
        self.goal = goal
        self.sex = sex
        self.birthDate = birthDate
        self.heightCm = heightCm
        self.currentWeightKg = currentWeightKg
        self.targetWeightKg = targetWeightKg
        self.weeklyPaceKg = weeklyPaceKg
        self.activityLevel = activityLevel
        self.exerciseFrequency = exerciseFrequency
        self.dietPreference = dietPreference
        self.obstacles = obstacles
        self.unitSystem = unitSystem
    }
}
