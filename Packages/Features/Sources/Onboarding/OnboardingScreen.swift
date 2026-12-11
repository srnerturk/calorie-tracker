import Domain

/// A screen on the onboarding navigation stack: a step of the flow, or the age-limit stop.
public enum OnboardingScreen: Hashable, Sendable {
    case step(OnboardingStep)
    /// Analysis §5.3: under 18.
    case underage
}

/// Safety stops shown as a sheet over the screen that triggered them.
public enum OnboardingSheet: Hashable, Identifiable, Sendable {
    /// Analysis §5.3: current BMI under 18.5 with the goal to lose weight.
    case losingWeightNotAdvised
    /// Analysis §5.3: target BMI under 18.5.
    case targetBelowHealthyBMI(suggestedMinimumKg: Int)

    public var id: Self {
        self
    }
}
