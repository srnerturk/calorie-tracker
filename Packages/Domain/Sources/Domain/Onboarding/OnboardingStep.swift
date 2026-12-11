/// The onboarding screens in analysis order (§5.1), except that activity comes before pace: the pace
/// screen needs TDEE to apply the minimum calorie floor (§6.4). Health and notification permission,
/// account and paywall screens join this list when those features are built.
public enum OnboardingStep: CaseIterable, Sendable {
    case welcome
    case goal
    case sex
    case birthDate
    case height
    case currentWeight
    case targetWeight
    case activity
    case pace
    case exercise
    case diet
    case obstacles
    case howItWorks
    case preparing
    case planResult

    /// Screens that ask a question and show the progress bar.
    var isQuestion: Bool {
        switch self {
        case .goal, .sex, .birthDate, .height, .currentWeight, .targetWeight, .activity,
             .pace, .exercise, .diet, .obstacles:
            true
        case .welcome, .howItWorks, .preparing, .planResult:
            false
        }
    }
}
