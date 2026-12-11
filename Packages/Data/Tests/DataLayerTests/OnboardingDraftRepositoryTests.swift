import DataLayer
import Domain
import Foundation
import Testing

@Suite("UserDefaultsOnboardingDraftRepository")
struct OnboardingDraftRepositoryTests {
    private let repository: OnboardingDraftRepository

    init() {
        repository = UserDefaultsOnboardingDraftRepository(suiteName: "test.\(UUID().uuidString)")
    }

    @Test("There is no draft before onboarding starts")
    func emptyByDefault() async throws {
        #expect(try await repository.loadDraft() == nil)
    }

    @Test("Every answer and the current screen survive a round trip")
    func fullRoundTrip() async throws {
        let draft = OnboardingDraft(
            answers: OnboardingAnswers(
                goal: .gain, sex: .female, birthDate: Fixtures.referenceDate, heightCm: 165.5, currentWeightKg: 55.2,
                targetWeightKg: 58, weeklyPaceKg: 0.25, activityLevel: .extraActive,
                exerciseFrequency: .fivePlusDays, dietPreference: .vegan, obstacles: Set(Obstacle.allCases),
                unitSystem: .imperial
            ),
            currentStep: .obstacles
        )

        try await repository.saveDraft(draft)

        #expect(try await repository.loadDraft() == draft)
    }

    @Test("Unanswered questions stay unanswered")
    func emptyAnswersRoundTrip() async throws {
        let draft = OnboardingDraft(answers: OnboardingAnswers(), currentStep: .goal)

        try await repository.saveDraft(draft)

        #expect(try await repository.loadDraft() == draft)
    }

    @Test("Saving again replaces the draft")
    func replaces() async throws {
        try await repository.saveDraft(OnboardingDraft(answers: OnboardingAnswers(), currentStep: .goal))

        try await repository.saveDraft(OnboardingDraft(answers: OnboardingAnswers(), currentStep: .sex))

        #expect(try await repository.loadDraft()?.currentStep == .sex)
    }

    @Test("Every screen can be resumed", arguments: OnboardingStep.allCases)
    func everyStep(step: OnboardingStep) async throws {
        try await repository.saveDraft(OnboardingDraft(answers: OnboardingAnswers(), currentStep: step))

        #expect(try await repository.loadDraft()?.currentStep == step)
    }

    @Test("A cleared draft is gone")
    func clear() async throws {
        try await repository.saveDraft(OnboardingDraft(answers: OnboardingAnswers(), currentStep: .goal))

        try await repository.clearDraft()

        #expect(try await repository.loadDraft() == nil)
    }
}
