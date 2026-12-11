import Domain
import Foundation
@testable import Onboarding
import Testing

@MainActor
@Suite("OnboardingViewModel · plan")
struct OnboardingPlanTests {
    private let calendar = OnboardingFixture.calendar
    private let today = OnboardingFixture.today

    @Test("Each pace option previews its plan, including when the calorie floor applies")
    func pacePreview() async throws {
        let viewModel = makeViewModel()
        await viewModel.start()
        fill(viewModel, with: .complete(goal: .lose))
        viewModel.setCurrentWeightKg(55)
        viewModel.setTargetWeightKg(50)
        viewModel.setHeightCm(150)
        viewModel.selectSex(.female)
        viewModel.selectActivity(.sedentary)

        let fastest = try #require(viewModel.planPreview(forPaceKg: 1.0))

        #expect(fastest.isCalorieFloorApplied)
    }

    @Test("The pace screen shows the daily calorie difference the pace actually produces")
    func dailyDifference() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        fill(viewModel, with: .complete(goal: .lose))

        #expect(viewModel.dailyEnergyDifferenceKcal(forPaceKg: 0.5) == 550)
    }

    @Test("Target feedback: how much to lose, the BMI at the target and whether it is in the healthy range")
    func targetFeedback() async throws {
        let viewModel = makeViewModel()
        await viewModel.start()
        fill(viewModel, with: .complete(goal: .lose))

        let feedback = try #require(viewModel.targetWeightFeedback)

        #expect(feedback.differenceKg == 8)
        #expect(abs(feedback.bodyMassIndex - 23.36) < 0.01)
        #expect(feedback.isInHealthyRange)
        #expect(!feedback.isAgainstGoal)
    }

    @Test("Target feedback flags a target on the wrong side of the current weight")
    func targetAgainstGoal() async throws {
        let viewModel = makeViewModel()
        await viewModel.start()
        fill(viewModel, with: .complete(goal: .lose))
        viewModel.setTargetWeightKg(90)

        #expect(try #require(viewModel.targetWeightFeedback).isAgainstGoal)
    }

    @Test("The healthy weight range and BMI follow the height")
    func healthyRange() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        viewModel.setHeightCm(178)

        #expect(viewModel.healthyWeightRangeKg == 59 ... 78)
        #expect(abs((viewModel.bodyMassIndex(forWeightKg: 52) ?? 0) - 16.41) < 0.01)
    }

    @Test("Preparing calculates the plan and then shows the result")
    func preparation() async throws {
        let viewModel = makeViewModel()
        await viewModel.start()
        fill(viewModel, with: .complete(goal: .lose))
        viewModel.path = [.step(.preparing)]

        await viewModel.runPreparation()

        let expected = try PlanCalculator(calendar: calendar).plan(
            for: #require(viewModel.answers.planInput),
            today: today
        )
        #expect(viewModel.plan == expected)
        #expect(viewModel.preparedStepCount == OnboardingViewModel.preparationStepCount)
        #expect(viewModel.path.last == .step(.planResult))
    }

    @Test("Finishing saves the plan and reports completion")
    func finish() async {
        let store = InMemoryStore()
        var finished = false
        let viewModel = makeViewModel(store: store, onFinished: { finished = true })
        await viewModel.start()
        fill(viewModel, with: .complete(goal: .lose))
        await viewModel.runPreparation()

        await viewModel.finish()

        #expect(viewModel.state == .completed)
        #expect(finished)
        #expect(await store.profiles.count == 1)
        #expect(await store.targets.first?.calories == viewModel.plan?.calories)
    }

    @Test("A failed save can be retried and does not finish onboarding")
    func finishFails() async {
        var finished = false
        let viewModel = makeViewModel(store: InMemoryStore(failsSaving: true), onFinished: { finished = true })
        await viewModel.start()
        fill(viewModel, with: .complete(goal: .lose))
        await viewModel.runPreparation()

        await viewModel.finish()

        #expect(viewModel.state == .saveFailed)
        #expect(!finished)
    }

    @Test("Analytics: each screen shown, the plan result and the completion (analysis §17)")
    func analytics() async {
        let analytics = RecordingAnalytics()
        let viewModel = makeViewModel(analytics: analytics)
        await viewModel.start()
        viewModel.selectGoal(.lose)

        await viewModel.confirm(.welcome)
        await viewModel.confirm(.goal)
        fill(viewModel, with: .complete(goal: .lose))
        viewModel.path = [.step(.preparing)]
        await viewModel.runPreparation()
        await viewModel.finish()

        #expect(analytics.events.prefix(2) == [
            .onboardingStepViewed(step: .goal, index: 1),
            .onboardingStepViewed(step: .sex, index: 2),
        ])
        #expect(analytics.events.contains(.planResultViewed))
        #expect(analytics.events.last == .onboardingCompleted(goal: .lose, weeklyPaceKg: 0.5))
    }
}
