import Foundation

/// Turns finished onboarding into the user's profile, first weight entry and first daily targets.
/// The profile is saved last: its presence is what marks onboarding as done.
public struct CompleteOnboarding: Sendable {
    public enum Failure: Error, Equatable {
        case incompleteAnswers
    }

    private let profiles: UserProfileRepository
    private let weights: WeightEntryRepository
    private let targets: DailyTargetsRepository
    private let drafts: OnboardingDraftRepository
    private let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID

    public init(
        profiles: UserProfileRepository,
        weights: WeightEntryRepository,
        targets: DailyTargetsRepository,
        drafts: OnboardingDraftRepository,
        now: @escaping @Sendable () -> Date = Date.init,
        makeID: @escaping @Sendable () -> UUID = UUID.init
    ) {
        self.profiles = profiles
        self.weights = weights
        self.targets = targets
        self.drafts = drafts
        self.now = now
        self.makeID = makeID
    }

    /// Saves `plan`, the one the user was shown, for `answers`.
    public func callAsFunction(_ answers: OnboardingAnswers, plan: PersonalPlan) async throws {
        guard let input = answers.planInput,
              let exerciseFrequency = answers.exerciseFrequency,
              let dietPreference = answers.dietPreference
        else { throw Failure.incompleteAnswers }
        let date = now()

        try await weights.save(WeightEntry(
            id: makeID(), date: date, weightKg: input.currentWeightKg, source: .manual, healthSampleID: nil
        ))
        try await targets.save(DailyTargets(
            id: makeID(), effectiveFrom: date, calories: plan.calories, proteinG: plan.macros.proteinG,
            carbsG: plan.macros.carbsG, fatG: plan.macros.fatG, waterMl: plan.waterMl, isManualOverride: false
        ))
        try await profiles.save(UserProfile(
            id: makeID(), sex: input.sex, birthDate: input.birthDate, heightCm: input.heightCm,
            unitSystem: answers.unitSystem, goal: input.goal, targetWeightKg: input.targetWeightKg,
            weeklyPaceKg: input.weeklyPaceKg, activityLevel: input.activityLevel,
            exerciseFrequency: exerciseFrequency, dietPreference: dietPreference, obstacles: answers.obstacles,
            createdAt: date, updatedAt: date
        ))
        try await drafts.clearDraft()
    }
}
