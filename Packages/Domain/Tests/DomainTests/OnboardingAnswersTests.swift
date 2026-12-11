import Domain
import Foundation
import Testing

@Suite("OnboardingAnswers")
struct OnboardingAnswersTests {
    @Test("Choosing a goal sets that goal's default pace")
    func goalSetsDefaultPace() {
        var answers = OnboardingAnswers()

        answers.selectGoal(.lose)

        #expect(answers.goal == .lose)
        #expect(answers.weeklyPaceKg == 0.5)
    }

    @Test("Changing the goal clears the target weight and resets the pace")
    func changingGoalResetsGoalAnswers() {
        var answers = OnboardingAnswers()
        answers.selectGoal(.lose)
        answers.targetWeightKg = 74
        answers.weeklyPaceKg = 1.0

        answers.selectGoal(.gain)

        #expect(answers.targetWeightKg == nil)
        #expect(answers.weeklyPaceKg == 0.25)
    }

    @Test("Choosing the same goal again keeps the target and pace")
    func reselectingGoalKeepsAnswers() {
        var answers = OnboardingAnswers()
        answers.selectGoal(.lose)
        answers.targetWeightKg = 74
        answers.weeklyPaceKg = 1.0

        answers.selectGoal(.lose)

        #expect(answers.targetWeightKg == 74)
        #expect(answers.weeklyPaceKg == 1.0)
    }

    @Test("Maintaining has no target weight or pace")
    func maintainingClearsPace() {
        var answers = OnboardingAnswers()
        answers.selectGoal(.lose)

        answers.selectGoal(.maintain)

        #expect(answers.weeklyPaceKg == nil)
    }

    @Test("Complete answers produce the plan input")
    func planInputWhenComplete() {
        let answers = OnboardingAnswers.complete(goal: .lose)

        #expect(answers.planInput == PlanInput(
            sex: .male, birthDate: OnboardingAnswers.sampleBirthDate, heightCm: 178, currentWeightKg: 82,
            goal: .lose, targetWeightKg: 74, weeklyPaceKg: 0.5, activityLevel: .moderatelyActive
        ))
    }

    @Test("Maintaining needs no target weight or pace for a plan input")
    func planInputWhenMaintaining() {
        #expect(OnboardingAnswers.complete(goal: .maintain).planInput != nil)
    }

    @Test("A missing required answer means no plan input", arguments: RequiredAnswer.allCases)
    func planInputMissingAnswer(field: RequiredAnswer) {
        var answers = OnboardingAnswers.complete(goal: .lose)
        answers.clear(field)

        #expect(answers.planInput == nil)
    }
}

extension OnboardingAnswers {
    static let sampleBirthDate = Date(timeIntervalSince1970: 700_000_000)

    /// Every answer filled in, as after the last question.
    static func complete(goal: Goal) -> OnboardingAnswers {
        var answers = OnboardingAnswers()
        answers.selectGoal(goal)
        answers.sex = .male
        answers.birthDate = sampleBirthDate
        answers.heightCm = 178
        answers.currentWeightKg = 82
        answers.targetWeightKg = goal == .maintain ? nil : (goal == .lose ? 74 : 90)
        answers.activityLevel = .moderatelyActive
        answers.exerciseFrequency = .oneToTwoDays
        answers.dietPreference = .standard
        return answers
    }

    mutating func clear(_ field: RequiredAnswer) {
        switch field {
        case .sex: sex = nil
        case .birthDate: birthDate = nil
        case .height: heightCm = nil
        case .currentWeight: currentWeightKg = nil
        case .targetWeight: targetWeightKg = nil
        case .activity: activityLevel = nil
        }
    }
}

enum RequiredAnswer: CaseIterable, Sendable {
    case sex, birthDate, height, currentWeight, targetWeight, activity
}
