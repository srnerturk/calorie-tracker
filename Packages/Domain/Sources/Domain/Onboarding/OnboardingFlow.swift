import Foundation

/// Position on the progress bar: "position/total" over the question screens that apply.
public struct OnboardingProgress: Equatable, Sendable {
    public let position: Int
    public let total: Int

    public init(position: Int, total: Int) {
        self.position = position
        self.total = total
    }
}

/// Where the flow goes after a screen is confirmed.
public enum OnboardingDestination: Equatable, Sendable {
    case step(OnboardingStep)
    /// Analysis §5.3: under 18, no plan.
    case underage
    /// Analysis §5.3: current BMI under 18.5 and the goal is to lose weight.
    case losingWeightNotAdvised
    /// Analysis §5.3: target BMI under 18.5.
    case targetBelowHealthyBMI(suggestedMinimumKg: Int)
    /// The last screen of the onboarding flow was confirmed.
    case completed
}

/// Order, conditional screens, required answers and safety stops of onboarding (analysis §5.1, §5.3).
public struct OnboardingFlow: Sendable {
    private let calendar: Calendar

    public init(calendar: Calendar) {
        self.calendar = calendar
    }

    /// Target weight and pace apply only when the goal changes weight (analysis §5.1, screens 7–8).
    public func steps(for answers: OnboardingAnswers) -> [OnboardingStep] {
        guard answers.goal == .maintain else { return OnboardingStep.allCases }
        return OnboardingStep.allCases.filter { $0 != .targetWeight && $0 != .pace }
    }

    public func progress(at step: OnboardingStep, answers: OnboardingAnswers) -> OnboardingProgress? {
        let questions = steps(for: answers).filter(\.isQuestion)
        guard let index = questions.firstIndex(of: step) else { return nil }
        return OnboardingProgress(position: index + 1, total: questions.count)
    }

    /// Whether the "Continue" button is enabled on `step`.
    public func canContinue(from step: OnboardingStep, answers: OnboardingAnswers) -> Bool {
        switch step {
        case .height: answers.heightCm.map(BodyMeasurementLimits.heightCm.contains) ?? false
        case .currentWeight: answers.currentWeightKg.map(BodyMeasurementLimits.weightKg.contains) ?? false
        case .targetWeight: isTargetWeightAcceptable(answers)
        case .planResult: answers.planInput != nil
        default: isAnswered(step, in: answers)
        }
    }

    public func destination(
        after step: OnboardingStep,
        answers: OnboardingAnswers,
        today: Date
    ) -> OnboardingDestination {
        if let stop = safetyStop(after: step, answers: answers, today: today) {
            return stop
        }
        let steps = steps(for: answers)
        guard let index = steps.firstIndex(of: step), index + 1 < steps.endIndex else { return .completed }
        return .step(steps[index + 1])
    }

    private func safetyStop(
        after step: OnboardingStep,
        answers: OnboardingAnswers,
        today: Date
    ) -> OnboardingDestination? {
        switch step {
        case .birthDate:
            guard let birthDate = answers.birthDate else { return nil }
            let age = OnboardingSafetyRules.age(birthDate: birthDate, on: today, calendar: calendar)
            return OnboardingSafetyRules.checkAge(age) == .underage ? .underage : nil
        case .currentWeight:
            guard let goal = answers.goal, let weight = answers.currentWeightKg, let height = answers.heightCm else {
                return nil
            }
            let check = OnboardingSafetyRules.checkGoal(goal, currentWeightKg: weight, heightCm: height)
            return check == .losingWeightNotAdvised ? .losingWeightNotAdvised : nil
        case .targetWeight:
            guard let target = answers.targetWeightKg, let height = answers.heightCm else { return nil }
            if case let .belowHealthyBMI(suggested) = OnboardingSafetyRules
                .checkTargetWeight(target, heightCm: height)
            {
                return .targetBelowHealthyBMI(suggestedMinimumKg: suggested)
            }
            return nil
        default:
            return nil
        }
    }

    /// Required single-choice questions; the rest need no answer to continue.
    private func isAnswered(_ step: OnboardingStep, in answers: OnboardingAnswers) -> Bool {
        switch step {
        case .goal: answers.goal != nil
        case .sex: answers.sex != nil
        case .birthDate: answers.birthDate != nil
        case .pace: answers.weeklyPaceKg != nil
        case .activity: answers.activityLevel != nil
        case .exercise: answers.exerciseFrequency != nil
        case .diet: answers.dietPreference != nil
        default: true
        }
    }

    private func isTargetWeightAcceptable(_ answers: OnboardingAnswers) -> Bool {
        guard let goal = answers.goal, let target = answers.targetWeightKg, let current = answers.currentWeightKg else {
            return false
        }
        return BodyMeasurementLimits.weightKg.contains(target)
            && GoalAdjustment.isTargetWeight(target, consistentWith: goal, currentWeightKg: current)
    }
}
