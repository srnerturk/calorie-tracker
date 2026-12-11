import Foundation

public enum AgeCheck: Equatable, Sendable {
    case allowed
    /// The app is for adults only; no plan is created (analysis §5.3).
    case underage
}

public enum TargetWeightCheck: Equatable, Sendable {
    case healthy
    case belowHealthyBMI(suggestedMinimumKg: Int)
}

public enum GoalCheck: Equatable, Sendable {
    case allowed
    /// Current BMI is below the healthy range; suggest maintaining or gaining instead.
    case losingWeightNotAdvised
}

/// Onboarding safety thresholds (analysis §5.3). Product defaults awaiting dietitian review.
public enum OnboardingSafetyRules {
    public static let minimumAgeYears = 18

    /// Completed years between `birthDate` and `today`.
    public static func age(birthDate: Date, on today: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.year], from: birthDate, to: today).year ?? 0
    }

    public static func checkAge(_ years: Int) -> AgeCheck {
        years >= minimumAgeYears ? .allowed : .underage
    }

    public static func checkTargetWeight(_ targetKg: Double, heightCm: Double) -> TargetWeightCheck {
        guard BodyMassIndex.value(weightKg: targetKg, heightCm: heightCm) < BodyMassIndex.minimumHealthy else {
            return .healthy
        }
        return .belowHealthyBMI(suggestedMinimumKg: BodyMassIndex.lowestHealthyWholeKg(heightCm: heightCm))
    }

    public static func checkGoal(_ goal: Goal, currentWeightKg: Double, heightCm: Double) -> GoalCheck {
        let currentBMI = BodyMassIndex.value(weightKg: currentWeightKg, heightCm: heightCm)
        return goal == .lose && currentBMI < BodyMassIndex.minimumHealthy ? .losingWeightNotAdvised : .allowed
    }
}
