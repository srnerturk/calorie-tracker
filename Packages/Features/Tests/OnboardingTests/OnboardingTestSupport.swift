import Domain
import Foundation
@testable import Onboarding

final class RecordingAnalytics: AnalyticsTracker, @unchecked Sendable {
    private(set) var events: [AnalyticsEvent] = []

    func track(_ event: AnalyticsEvent) {
        events.append(event)
    }
}

enum OnboardingFixture {
    static let calendar = Calendar(identifier: .gregorian)
    static let today = Date(timeIntervalSince1970: 1_796_000_000)
}

@MainActor
func makeViewModel(
    store: InMemoryStore = InMemoryStore(),
    locale: Locale = Locale(identifier: "tr_TR"),
    analytics: RecordingAnalytics = RecordingAnalytics(),
    onFinished: @escaping @MainActor () -> Void = {}
) -> OnboardingViewModel {
    let today = OnboardingFixture.today
    return OnboardingViewModel(
        drafts: store,
        completeOnboarding: CompleteOnboarding(
            profiles: store, weights: store, targets: store, drafts: store, now: { today }
        ),
        calendar: OnboardingFixture.calendar,
        locale: locale,
        now: { today },
        pause: { _ in },
        analytics: analytics,
        onFinished: onFinished
    )
}

/// Answers every question through the view model's intents.
@MainActor
func fill(_ viewModel: OnboardingViewModel, with answers: OnboardingAnswers) {
    if let goal = answers.goal {
        viewModel.selectGoal(goal)
    }
    answers.sex.map(viewModel.selectSex)
    answers.birthDate.map(viewModel.setBirthDate)
    answers.heightCm.map(viewModel.setHeightCm)
    answers.currentWeightKg.map(viewModel.setCurrentWeightKg)
    answers.targetWeightKg.map(viewModel.setTargetWeightKg)
    answers.weeklyPaceKg.map(viewModel.selectPace)
    answers.activityLevel.map(viewModel.selectActivity)
    answers.exerciseFrequency.map(viewModel.selectExercise)
    answers.dietPreference.map(viewModel.selectDiet)
}

extension OnboardingAnswers {
    /// Every answer filled in, as after the last question.
    static func complete(goal: Goal) -> OnboardingAnswers {
        var answers = OnboardingAnswers()
        answers.selectGoal(goal)
        answers.sex = .male
        answers.birthDate = Date(timeIntervalSince1970: 700_000_000)
        answers.heightCm = 178
        answers.currentWeightKg = 82
        answers.targetWeightKg = goal == .maintain ? nil : (goal == .lose ? 74 : 90)
        answers.activityLevel = .moderatelyActive
        answers.exerciseFrequency = .oneToTwoDays
        answers.dietPreference = .standard
        return answers
    }
}
