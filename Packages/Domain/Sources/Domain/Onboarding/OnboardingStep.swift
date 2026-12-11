/// The onboarding screens in analysis order (§5.1). Health and notification permission, account and
/// paywall screens join this list when those features are built.
public enum OnboardingStep: CaseIterable, Sendable {
    case welcome
    case goal
    case sex
    case birthDate
    case height
    case currentWeight
    case targetWeight
    case pace
    case activity
    case exercise
    case diet
    case obstacles
    case howItWorks
    case preparing
    case planResult

    /// Screens that ask a question and show the progress bar.
    var isQuestion: Bool {
        switch self {
        case .goal, .sex, .birthDate, .height, .currentWeight, .targetWeight, .pace,
             .activity, .exercise, .diet, .obstacles:
            true
        case .welcome, .howItWorks, .preparing, .planResult:
            false
        }
    }
}
