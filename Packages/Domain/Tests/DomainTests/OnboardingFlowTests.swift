import Domain
import Foundation
import Testing

/// Analysis §5.1 (order, conditional screens) and §5.3 (where the safety rules stop the flow).
/// Activity comes before pace, unlike the analysis table: the pace screen needs TDEE to apply the §6.4 floor
/// (decided 2026-12-11).
@Suite("OnboardingFlow")
struct OnboardingFlowTests {
    private let calendar = Calendar(identifier: .gregorian)
    private let today = Date(timeIntervalSince1970: 1_796_000_000)
    private var flow: OnboardingFlow {
        OnboardingFlow(calendar: calendar)
    }

    @Test("All screens in the analysis order when the goal involves a weight change", arguments: [Goal.lose, .gain])
    func stepsWithWeightChange(goal: Goal) {
        #expect(flow.steps(for: .complete(goal: goal)) == [
            .welcome, .goal, .sex, .birthDate, .height, .currentWeight, .targetWeight, .activity,
            .pace, .exercise, .diet, .obstacles, .howItWorks, .preparing, .planResult,
        ])
    }

    @Test("Maintaining skips the target weight and pace screens")
    func stepsWhenMaintaining() {
        let steps = flow.steps(for: .complete(goal: .maintain))

        #expect(!steps.contains(.targetWeight))
        #expect(!steps.contains(.pace))
    }

    @Test("Before a goal is chosen, every screen is listed")
    func stepsWithoutGoal() {
        #expect(flow.steps(for: OnboardingAnswers()).contains(.pace))
    }

    @Test("Progress counts only the question screens that apply")
    func progress() {
        #expect(flow.progress(at: .goal, answers: .complete(goal: .lose)) == OnboardingProgress(position: 1, total: 11))
        #expect(flow.progress(at: .obstacles, answers: .complete(goal: .lose)) == OnboardingProgress(
            position: 11,
            total: 11
        ))
        #expect(flow.progress(at: .activity, answers: .complete(goal: .maintain)) == OnboardingProgress(
            position: 6,
            total: 9
        ))
    }

    @Test(
        "Screens that are not questions show no progress",
        arguments: [OnboardingStep.welcome, .howItWorks, .planResult]
    )
    func noProgressOutsideQuestions(step: OnboardingStep) {
        #expect(flow.progress(at: step, answers: .complete(goal: .lose)) == nil)
    }

    @Test("A required question cannot be left unanswered")
    func requiredQuestion() {
        var answers = OnboardingAnswers()
        #expect(!flow.canContinue(from: .goal, answers: answers))

        answers.selectGoal(.lose)
        #expect(flow.canContinue(from: .goal, answers: answers))
    }

    @Test("Obstacles are optional")
    func obstaclesAreOptional() {
        #expect(flow.canContinue(from: .obstacles, answers: .complete(goal: .lose)))
    }

    @Test("Height and weight must be inside the accepted ranges")
    func measurementRanges() {
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.heightCm = 119
        answers.currentWeightKg = 301

        #expect(!flow.canContinue(from: .height, answers: answers))
        #expect(!flow.canContinue(from: .currentWeight, answers: answers))
    }

    @Test("The target weight must move in the direction of the goal")
    func targetDirection() {
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.targetWeightKg = 85

        #expect(!flow.canContinue(from: .targetWeight, answers: answers))
    }

    @Test("Under 18 stops the flow after the birth date")
    func underageStopsFlow() throws {
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.birthDate = try #require(calendar.date(byAdding: DateComponents(year: -18, day: 1), to: today))

        #expect(flow.destination(after: .birthDate, answers: answers, today: today) == .underage)
    }

    @Test("Exactly 18 continues to the height screen")
    func adultContinues() throws {
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.birthDate = try #require(calendar.date(byAdding: .year, value: -18, to: today))

        #expect(flow.destination(after: .birthDate, answers: answers, today: today) == .step(.height))
    }

    @Test("Losing weight while underweight is stopped after the current weight")
    func underweightCannotLose() {
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.currentWeightKg = 55 // BMI 17.4 at 178 cm

        #expect(flow.destination(after: .currentWeight, answers: answers, today: today) == .losingWeightNotAdvised)
    }

    @Test("Maintaining goes from the current weight straight to activity")
    func maintainingSkipsToActivity() {
        let destination = flow.destination(after: .currentWeight, answers: .complete(goal: .maintain), today: today)

        #expect(destination == .step(.activity))
    }

    @Test("A target under BMI 18.5 is stopped with the suggested minimum")
    func unhealthyTargetStopsFlow() {
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.targetWeightKg = 52

        let destination = flow.destination(after: .targetWeight, answers: answers, today: today)

        #expect(destination == .targetBelowHealthyBMI(suggestedMinimumKg: 59))
    }

    @Test("A healthy target continues to the activity screen")
    func healthyTargetContinues() {
        let destination = flow.destination(after: .targetWeight, answers: .complete(goal: .lose), today: today)

        #expect(destination == .step(.activity))
    }

    @Test("Activity leads to the pace screen when the goal changes weight")
    func activityBeforePace() {
        #expect(flow.destination(after: .activity, answers: .complete(goal: .lose), today: today) == .step(.pace))
    }

    @Test("Activity leads to exercise when maintaining")
    func activityToExerciseWhenMaintaining() {
        #expect(flow
            .destination(after: .activity, answers: .complete(goal: .maintain), today: today) == .step(.exercise))
    }

    @Test("The plan result is the last screen of this flow")
    func planResultCompletes() {
        #expect(flow.destination(after: .planResult, answers: .complete(goal: .lose), today: today) == .completed)
    }
}
