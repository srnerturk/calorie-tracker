import Foundation

/// The answers collected in onboarding that drive the personal plan (analysis §5, §13).
/// Current weight is not stored here; it is the latest ``WeightEntry``.
public struct UserProfile: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var sex: Sex
    public var birthDate: Date
    public var heightCm: Double
    public var unitSystem: UnitSystem
    public var goal: Goal
    /// `nil` when the goal is ``Goal/maintain``.
    public var targetWeightKg: Double?
    /// `nil` when the goal is ``Goal/maintain``.
    public var weeklyPaceKg: Double?
    public var activityLevel: ActivityLevel
    public var exerciseFrequency: ExerciseFrequency
    public var dietPreference: DietPreference
    public var obstacles: Set<Obstacle>
    public let createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID,
        sex: Sex,
        birthDate: Date,
        heightCm: Double,
        unitSystem: UnitSystem,
        goal: Goal,
        targetWeightKg: Double?,
        weeklyPaceKg: Double?,
        activityLevel: ActivityLevel,
        exerciseFrequency: ExerciseFrequency,
        dietPreference: DietPreference,
        obstacles: Set<Obstacle>,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.sex = sex
        self.birthDate = birthDate
        self.heightCm = heightCm
        self.unitSystem = unitSystem
        self.goal = goal
        self.targetWeightKg = targetWeightKg
        self.weeklyPaceKg = weeklyPaceKg
        self.activityLevel = activityLevel
        self.exerciseFrequency = exerciseFrequency
        self.dietPreference = dietPreference
        self.obstacles = obstacles
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public enum Sex: CaseIterable, Sendable {
    case female
    case male
}

public enum UnitSystem: CaseIterable, Sendable {
    case metric
    case imperial
}

public enum Goal: CaseIterable, Sendable {
    case lose
    case maintain
    case gain
}

/// Analysis §5.2. Multipliers belong to plan calculation, not to this type.
public enum ActivityLevel: CaseIterable, Sendable {
    case sedentary
    case lightlyActive
    case moderatelyActive
    case veryActive
    case extraActive
}

/// Weekly exercise days: 0 / 1–2 / 3–4 / 5+ (analysis §5.1, screen 10).
public enum ExerciseFrequency: CaseIterable, Sendable {
    case none
    case oneToTwoDays
    case threeToFourDays
    case fivePlusDays
}

public enum DietPreference: CaseIterable, Sendable {
    case standard
    case vegetarian
    case vegan
    case pescatarian
}

/// "What challenges you most?" (analysis §5.1, screen 12). Not used in plan calculation.
public enum Obstacle: CaseIterable, Sendable {
    case consistency
    case snacking
    case time
    case motivation
    case notKnowingWhatToEat
}
