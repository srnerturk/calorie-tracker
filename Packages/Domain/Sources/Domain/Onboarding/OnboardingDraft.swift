/// Onboarding left halfway: the answers so far and the screen to resume on (analysis §5).
public struct OnboardingDraft: Equatable, Sendable {
    public var answers: OnboardingAnswers
    public var currentStep: OnboardingStep

    public init(answers: OnboardingAnswers, currentStep: OnboardingStep) {
        self.answers = answers
        self.currentStep = currentStep
    }
}
