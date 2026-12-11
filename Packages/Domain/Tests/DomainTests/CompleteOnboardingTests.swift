import Domain
import Foundation
import Testing

@Suite("CompleteOnboarding")
struct CompleteOnboardingTests {
    private let now = Date(timeIntervalSince1970: 1_796_000_000)
    private let id = UUID()
    private let plan = PersonalPlan(
        calories: 2190, macros: MacroTargets(proteinG: 165, carbsG: 220, fatG: 75), waterMl: 2750,
        isCalorieFloorApplied: false, effectiveWeeklyPaceKg: 0.5, estimatedGoalDate: nil
    )

    @Test("Saves the profile from the answers")
    func savesProfile() async throws {
        let store = RecordingStore()
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.obstacles = [.snacking]

        try await makeUseCase(store).callAsFunction(answers, plan: plan)

        #expect(await store.profiles == [UserProfile(
            id: id, sex: .male, birthDate: OnboardingAnswers.sampleBirthDate, heightCm: 178, unitSystem: .metric,
            goal: .lose, targetWeightKg: 74, weeklyPaceKg: 0.5, activityLevel: .moderatelyActive,
            exerciseFrequency: .oneToTwoDays, dietPreference: .standard, obstacles: [.snacking],
            createdAt: now, updatedAt: now
        )])
    }

    @Test("Records the current weight as the first manual weight entry")
    func savesCurrentWeight() async throws {
        let store = RecordingStore()

        try await makeUseCase(store).callAsFunction(.complete(goal: .lose), plan: plan)

        #expect(await store.weights == [WeightEntry(
            id: id,
            date: now,
            weightKg: 82,
            source: .manual,
            healthSampleID: nil
        )])
    }

    @Test("Saves the plan as the first version of the daily targets, effective now")
    func savesTargets() async throws {
        let store = RecordingStore()

        try await makeUseCase(store).callAsFunction(.complete(goal: .lose), plan: plan)

        #expect(await store.targets == [DailyTargets(
            id: id, effectiveFrom: now, calories: 2190, proteinG: 165, carbsG: 220, fatG: 75, waterMl: 2750,
            isManualOverride: false
        )])
    }

    @Test("Discards the onboarding draft once everything is saved")
    func clearsDraft() async throws {
        let store = RecordingStore()

        try await makeUseCase(store).callAsFunction(.complete(goal: .lose), plan: plan)

        #expect(await store.draftCleared)
    }

    @Test("The profile, which marks onboarding as done, is not saved when an earlier save fails")
    func profileNotSavedAfterFailure() async {
        let store = RecordingStore(failingTargets: true)

        await #expect(throws: (any Error).self) {
            try await makeUseCase(store).callAsFunction(.complete(goal: .lose), plan: plan)
        }
        #expect(await store.profiles.isEmpty)
        #expect(await !store.draftCleared)
    }

    @Test("Incomplete answers are rejected without saving anything")
    func rejectsIncompleteAnswers() async {
        let store = RecordingStore()
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.dietPreference = nil

        await #expect(throws: CompleteOnboarding.Failure.incompleteAnswers) {
            try await makeUseCase(store).callAsFunction(answers, plan: plan)
        }
        #expect(await store.isEmpty)
    }

    private func makeUseCase(_ store: RecordingStore) -> CompleteOnboarding {
        CompleteOnboarding(
            profiles: store, weights: store, targets: store, drafts: store,
            now: { [now] in now }, makeID: { [id] in id }
        )
    }
}

private struct StubError: Error {}

private actor RecordingStore: UserProfileRepository, WeightEntryRepository, DailyTargetsRepository,
    OnboardingDraftRepository
{
    private(set) var profiles: [UserProfile] = []
    private(set) var weights: [WeightEntry] = []
    private(set) var targets: [DailyTargets] = []
    private(set) var draftCleared = false
    private let failingTargets: Bool

    init(failingTargets: Bool = false) {
        self.failingTargets = failingTargets
    }

    var isEmpty: Bool {
        profiles.isEmpty && weights.isEmpty && targets.isEmpty && !draftCleared
    }

    func currentProfile() async throws -> UserProfile? {
        profiles.last
    }

    func save(_ profile: UserProfile) async throws {
        profiles.append(profile)
    }

    func latestEntry() async throws -> WeightEntry? {
        weights.last
    }

    func entries(in _: DateInterval) async throws -> [WeightEntry] {
        weights
    }

    func save(_ entry: WeightEntry) async throws {
        weights.append(entry)
    }

    func delete(id _: WeightEntry.ID) async throws {}

    func targets(effectiveOn _: Date) async throws -> DailyTargets? {
        targets.last
    }

    func save(_ targets: DailyTargets) async throws {
        if failingTargets {
            throw StubError()
        }
        self.targets.append(targets)
    }

    func loadDraft() async throws -> OnboardingDraft? {
        nil
    }

    func saveDraft(_: OnboardingDraft) async throws {}

    func clearDraft() async throws {
        draftCleared = true
    }
}
