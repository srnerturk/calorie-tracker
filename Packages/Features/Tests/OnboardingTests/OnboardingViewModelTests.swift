import Domain
import Foundation
@testable import Onboarding
import Testing

@MainActor
@Suite("OnboardingViewModel · flow")
struct OnboardingViewModelTests {
    private let calendar = OnboardingFixture.calendar
    private let today = OnboardingFixture.today

    // MARK: Starting and resuming

    @Test("Without a draft, onboarding starts on the welcome screen")
    func startsFresh() async {
        let viewModel = makeViewModel()

        await viewModel.start()

        #expect(viewModel.state == .inProgress)
        #expect(viewModel.path.isEmpty)
        #expect(viewModel.answers.goal == nil)
    }

    @Test("Measurements default to imperial on a US locale")
    func imperialOnUSLocale() async {
        let viewModel = makeViewModel(locale: Locale(identifier: "en_US"))

        await viewModel.start()

        #expect(viewModel.answers.unitSystem == .imperial)
    }

    @Test("A draft resumes on its screen with every earlier screen behind it")
    func resumesDraft() async {
        var answers = OnboardingAnswers()
        answers.selectGoal(.lose)
        answers.sex = .female
        let viewModel = makeViewModel(store: InMemoryStore(draft: OnboardingDraft(
            answers: answers,
            currentStep: .birthDate
        )))

        await viewModel.start()

        #expect(viewModel.path == [.step(.goal), .step(.sex), .step(.birthDate)])
        #expect(viewModel.answers == answers)
    }

    @Test("A draft left on the plan screens resumes by preparing the plan again")
    func resumesAtPreparation() async {
        let viewModel = makeViewModel(
            store: InMemoryStore(draft: OnboardingDraft(answers: .complete(goal: .lose), currentStep: .planResult))
        )

        await viewModel.start()

        #expect(viewModel.path.last == .step(.preparing))
    }

    // MARK: Moving through the questions

    @Test("Continuing moves to the next screen and saves the draft there")
    func continueMovesOnAndSavesDraft() async {
        let store = InMemoryStore()
        let viewModel = makeViewModel(store: store)
        await viewModel.start()
        viewModel.selectGoal(.lose)

        await viewModel.confirm(.goal)

        #expect(viewModel.path == [.step(.sex)])
        await viewModel.pendingDraftSave?.value
        #expect(await store.draft == OnboardingDraft(answers: viewModel.answers, currentStep: .sex))
    }

    @Test("Continuing without a required answer does nothing")
    func continueNeedsAnswer() async {
        let viewModel = makeViewModel()
        await viewModel.start()

        await viewModel.confirm(.goal)

        #expect(viewModel.path.isEmpty)
    }

    @Test("Going back removes the current screen and saves the draft on the previous one")
    func goBack() async {
        let store = InMemoryStore()
        let viewModel = makeViewModel(store: store)
        await viewModel.start()
        viewModel.path = [.step(.goal), .step(.sex)]

        viewModel.goBack()

        #expect(viewModel.path == [.step(.goal)])
        await viewModel.pendingDraftSave?.value
        #expect(await store.draft?.currentStep == .goal)
    }

    @Test("A measurement screen starts from a default value, keeping one already given")
    func measurementDefaults() async {
        let viewModel = makeViewModel()
        await viewModel.start()

        viewModel.prepare(.height)
        viewModel.prepare(.currentWeight)
        viewModel.setHeightCm(182)
        viewModel.prepare(.height)

        #expect(viewModel.answers.heightCm == 182)
        #expect(viewModel.answers.currentWeightKg == OnboardingViewModel.Defaults.weightKg)
    }

    @Test("The target weight starts a few kilograms from the current weight in the goal's direction")
    func targetDefault() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        viewModel.selectGoal(.gain)
        viewModel.setCurrentWeightKg(60)

        viewModel.prepare(.targetWeight)

        #expect(viewModel.answers.targetWeightKg == 60 + OnboardingViewModel.Defaults.targetOffsetKg)
    }

    @Test("Obstacles toggle on and off")
    func toggleObstacle() async {
        let viewModel = makeViewModel()
        await viewModel.start()

        viewModel.toggleObstacle(.snacking)
        viewModel.toggleObstacle(.time)
        viewModel.toggleObstacle(.snacking)

        #expect(viewModel.answers.obstacles == [.time])
    }

    // MARK: Safety stops

    @Test("Under 18 shows the age limit screen; correcting the date returns to it")
    func underage() async throws {
        let viewModel = makeViewModel()
        await viewModel.start()
        viewModel.path = [.step(.goal), .step(.sex), .step(.birthDate)]
        try viewModel.setBirthDate(#require(calendar.date(byAdding: .year, value: -17, to: today)))

        await viewModel.confirm(.birthDate)
        #expect(viewModel.path.last == .underage)

        viewModel.correctBirthDate()
        #expect(viewModel.path.last == .step(.birthDate))
    }

    @Test("Losing weight while underweight asks for another goal, then continues with it")
    func losingNotAdvised() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        viewModel.selectGoal(.lose)
        viewModel.setHeightCm(178)
        viewModel.setCurrentWeightKg(55)
        viewModel.path = [.step(.goal), .step(.sex), .step(.birthDate), .step(.height), .step(.currentWeight)]

        await viewModel.confirm(.currentWeight)
        #expect(viewModel.sheet == .losingWeightNotAdvised)

        await viewModel.chooseGoalInstead(.gain)
        #expect(viewModel.sheet == nil)
        #expect(viewModel.answers.goal == .gain)
        #expect(viewModel.path.last == .step(.targetWeight))
    }

    @Test("A target under the healthy range offers the lowest healthy target, which continues the flow")
    func unhealthyTarget() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        viewModel.selectGoal(.lose)
        viewModel.setHeightCm(178)
        viewModel.setCurrentWeightKg(82)
        viewModel.setTargetWeightKg(52)
        viewModel.path = [.step(.targetWeight)]

        await viewModel.confirm(.targetWeight)
        #expect(viewModel.sheet == .targetBelowHealthyBMI(suggestedMinimumKg: 59))

        await viewModel.acceptSuggestedTarget(59)
        #expect(viewModel.sheet == nil)
        #expect(viewModel.answers.targetWeightKg == 59)
        #expect(viewModel.path.last == .step(.activity))
    }

    @Test("Keeping the unhealthy target open just closes the sheet")
    func changeTargetClosesSheet() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        viewModel.sheet = .targetBelowHealthyBMI(suggestedMinimumKg: 59)

        viewModel.dismissSheet()

        #expect(viewModel.sheet == nil)
    }
}
