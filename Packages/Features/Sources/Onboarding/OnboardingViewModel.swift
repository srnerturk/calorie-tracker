import Domain
import Foundation
import Observation

/// Drives onboarding from the welcome screen to the plan result (analysis §5, §6): answers, navigation,
/// safety stops, the resumable draft, plan preparation and saving.
@MainActor
@Observable
public final class OnboardingViewModel {
    public enum State: Equatable {
        case loading
        case inProgress
        case saving
        case saveFailed
        case completed
    }

    /// Starting values for the pickers; the user adjusts from here.
    enum Defaults {
        static let ageYears = 30
        static let heightCm = 170.0
        static let weightKg = 70.0
        static let targetOffsetKg = 5.0
    }

    /// "Plan hazırlanıyor" shows this many steps, one after another (design 05).
    public static let preparationStepCount = 4
    private static let preparationStepDuration = Duration.milliseconds(900)

    public private(set) var state: State = .loading
    public private(set) var answers = OnboardingAnswers()
    /// Bound to the onboarding `NavigationStack`; empty means the welcome screen.
    public var path: [OnboardingScreen] = [] {
        didSet { pathChanged() }
    }

    public var sheet: OnboardingSheet?
    public private(set) var plan: PersonalPlan?
    public private(set) var preparedStepCount = 0
    /// The latest draft write, so tests can wait for it.
    private(set) var pendingDraftSave: Task<Void, Never>?

    private let flow: OnboardingFlow
    private let calculator: PlanCalculator
    private let drafts: OnboardingDraftRepository
    private let completeOnboarding: CompleteOnboarding
    private let calendar: Calendar
    private let locale: Locale
    private let now: @Sendable () -> Date
    private let pause: @Sendable (Duration) async throws -> Void
    private let analytics: AnalyticsTracker
    private let onFinished: @MainActor () -> Void

    /// - Parameter pause: waits between preparation steps; tests pass one that returns at once.
    public init(
        drafts: OnboardingDraftRepository,
        completeOnboarding: CompleteOnboarding,
        calendar: Calendar = .current,
        locale: Locale = .current,
        now: @escaping @Sendable () -> Date = Date.init,
        pause: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) },
        analytics: AnalyticsTracker,
        onFinished: @escaping @MainActor () -> Void
    ) {
        flow = OnboardingFlow(calendar: calendar)
        calculator = PlanCalculator(calendar: calendar)
        self.drafts = drafts
        self.completeOnboarding = completeOnboarding
        self.calendar = calendar
        self.locale = locale
        self.now = now
        self.pause = pause
        self.analytics = analytics
        self.onFinished = onFinished
    }

    // MARK: Lifecycle

    /// Restores a draft, if any (analysis §5: resume where the user left off).
    public func start() async {
        if let draft = try? await drafts.loadDraft() {
            answers = draft.answers
            let resumeStep = draft.currentStep == .planResult ? .preparing : draft.currentStep
            path = screens(upTo: resumeStep)
        } else {
            answers.unitSystem = locale.measurementSystem == .metric ? .metric : .imperial
        }
        state = .inProgress
    }

    // MARK: Navigation

    public var currentStep: OnboardingStep {
        path.last.flatMap(\.step) ?? .welcome
    }

    public func canContinue(from step: OnboardingStep) -> Bool {
        flow.canContinue(from: step, answers: answers)
    }

    public func progress(at step: OnboardingStep) -> OnboardingProgress? {
        flow.progress(at: step, answers: answers)
    }

    /// The "Continue" button of `step`.
    public func confirm(_ step: OnboardingStep) async {
        guard canContinue(from: step) else { return }
        switch flow.destination(after: step, answers: answers, today: now()) {
        case let .step(next): path.append(.step(next))
        case .underage: path.append(.underage)
        case .losingWeightNotAdvised: sheet = .losingWeightNotAdvised
        case let .targetBelowHealthyBMI(suggested): sheet = .targetBelowHealthyBMI(suggestedMinimumKg: suggested)
        case .completed: await finish()
        }
    }

    public func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    /// Fills a picker screen's starting value the first time it appears.
    public func prepare(_ step: OnboardingStep) {
        switch step {
        case .birthDate where answers.birthDate == nil:
            answers.birthDate = calendar.date(byAdding: .year, value: -Defaults.ageYears, to: now())
        case .height where answers.heightCm == nil:
            answers.heightCm = Defaults.heightCm
        case .currentWeight where answers.currentWeightKg == nil:
            answers.currentWeightKg = Defaults.weightKg
        case .targetWeight where answers.targetWeightKg == nil:
            answers.targetWeightKg = defaultTargetWeightKg()
        default:
            break
        }
    }

    // MARK: Answers

    public func selectGoal(_ goal: Goal) {
        answers.selectGoal(goal)
    }

    public func selectSex(_ sex: Sex) {
        answers.sex = sex
    }

    public func setBirthDate(_ date: Date) {
        answers.birthDate = date
    }

    public func setHeightCm(_ heightCm: Double) {
        answers.heightCm = heightCm
    }

    public func setCurrentWeightKg(_ weightKg: Double) {
        answers.currentWeightKg = weightKg
    }

    public func setTargetWeightKg(_ weightKg: Double) {
        answers.targetWeightKg = weightKg
    }

    public func selectPace(_ paceKg: Double) {
        answers.weeklyPaceKg = paceKg
    }

    public func selectActivity(_ level: ActivityLevel) {
        answers.activityLevel = level
    }

    public func selectExercise(_ frequency: ExerciseFrequency) {
        answers.exerciseFrequency = frequency
    }

    public func selectDiet(_ preference: DietPreference) {
        answers.dietPreference = preference
    }

    public func toggleObstacle(_ obstacle: Obstacle) {
        if answers.obstacles.contains(obstacle) {
            answers.obstacles.remove(obstacle)
        } else {
            answers.obstacles.insert(obstacle)
        }
    }

    public func setUnitSystem(_ unitSystem: UnitSystem) {
        answers.unitSystem = unitSystem
    }

    /// Completed years on the birth date screen.
    public var ageYears: Int? {
        answers.birthDate.map { OnboardingSafetyRules.age(birthDate: $0, on: now(), calendar: calendar) }
    }

    /// The plan this pace would give, for the pace screen's date and floor warning (analysis §6.3, §6.4).
    public func planPreview(forPaceKg paceKg: Double) -> PersonalPlan? {
        var candidate = answers
        candidate.weeklyPaceKg = paceKg
        return candidate.planInput.map { calculator.plan(for: $0, today: now()) }
    }

    /// Calories a day below (losing) or above (gaining) TDEE at this pace, after the floor (analysis §6.3, §6.4).
    public func dailyEnergyDifferenceKcal(forPaceKg paceKg: Double) -> Int? {
        guard let goal = answers.goal, let pace = planPreview(forPaceKg: paceKg)?.effectiveWeeklyPaceKg else {
            return nil
        }
        return Int(abs(GoalAdjustment.dailyEnergyDeltaKcal(goal: goal, weeklyPaceKg: pace)).rounded())
    }

    /// What the target weight screen says about the chosen target.
    public var targetWeightFeedback: TargetWeightFeedback? {
        guard let goal = answers.goal, let current = answers.currentWeightKg, let target = answers.targetWeightKg,
              let bmi = bodyMassIndex(forWeightKg: target)
        else { return nil }
        return TargetWeightFeedback(
            differenceKg: abs(current - target),
            bodyMassIndex: bmi,
            isInHealthyRange: (BodyMassIndex.minimumHealthy ... BodyMassIndex.maximumHealthy).contains(bmi),
            isAgainstGoal: !GoalAdjustment.isTargetWeight(target, consistentWith: goal, currentWeightKg: current)
        )
    }

    public func bodyMassIndex(forWeightKg weightKg: Double) -> Double? {
        answers.heightCm.map { BodyMassIndex.value(weightKg: weightKg, heightCm: $0) }
    }

    public var healthyWeightRangeKg: ClosedRange<Int>? {
        answers.heightCm.map(BodyMassIndex.healthyWeightRangeKg(heightCm:))
    }

    // MARK: Safety stops

    /// "Correct my date of birth" on the age-limit screen.
    public func correctBirthDate() {
        if path.last == .underage {
            path.removeLast()
        }
    }

    /// Picks maintain or gain instead of losing weight while underweight, and continues.
    public func chooseGoalInstead(_ goal: Goal) async {
        answers.selectGoal(goal)
        sheet = nil
        await confirm(.currentWeight)
    }

    /// "Set my target to N kg" on the unhealthy-target sheet, and continues.
    public func acceptSuggestedTarget(_ weightKg: Int) async {
        answers.targetWeightKg = Double(weightKg)
        sheet = nil
        await confirm(.targetWeight)
    }

    public func dismissSheet() {
        sheet = nil
    }

    // MARK: Plan

    /// Runs the "preparing your plan" animation, then shows the result. The plan itself is ready at once.
    public func runPreparation() async {
        guard let input = answers.planInput else { return }
        plan = calculator.plan(for: input, today: now())
        preparedStepCount = 0
        for step in 1 ... Self.preparationStepCount {
            try? await pause(Self.preparationStepDuration)
            preparedStepCount = step
        }
        if currentStep == .preparing {
            path.append(.step(.planResult))
        }
    }

    /// Saves the plan the user was shown and leaves onboarding.
    public func finish() async {
        guard let plan else { return }
        state = .saving
        do {
            try await completeOnboarding(answers, plan: plan)
            state = .completed
            if let goal = answers.goal {
                analytics.track(.onboardingCompleted(goal: goal, weeklyPaceKg: answers.planInput?.weeklyPaceKg))
            }
            onFinished()
        } catch {
            state = .saveFailed
        }
    }

    // MARK: Private

    private func screens(upTo step: OnboardingStep) -> [OnboardingScreen] {
        let steps = flow.steps(for: answers)
        guard let index = steps.firstIndex(of: step) else { return [] }
        return steps[...index].filter { $0 != .welcome }.map(OnboardingScreen.step)
    }

    private func defaultTargetWeightKg() -> Double? {
        guard let current = answers.currentWeightKg else { return nil }
        switch answers.goal {
        case .lose: return current - Defaults.targetOffsetKg
        case .gain: return current + Defaults.targetOffsetKg
        case .maintain, nil: return nil
        }
    }

    /// Records the screen shown (analysis §17) and saves the draft there. Nothing happens while restoring.
    private func pathChanged() {
        guard state == .inProgress else { return }
        if let step = path.last?.step {
            analytics.track(.onboardingStepViewed(step: step, index: path.count))
            if step == .planResult {
                analytics.track(.planResultViewed)
            }
        }
        saveDraft()
    }

    private func saveDraft() {
        let draft = OnboardingDraft(answers: answers, currentStep: currentStep)
        let drafts = drafts
        pendingDraftSave = Task {
            // Losing a draft only costs the user re-answering; it must never interrupt onboarding.
            try? await drafts.saveDraft(draft)
        }
    }
}

public struct TargetWeightFeedback: Equatable, Sendable {
    public let differenceKg: Double
    public let bodyMassIndex: Double
    public let isInHealthyRange: Bool
    /// Losing with a target above the current weight, or gaining with one below it.
    public let isAgainstGoal: Bool
}

private extension OnboardingScreen {
    var step: OnboardingStep? {
        if case let .step(step) = self {
            return step
        }
        return nil
    }
}
