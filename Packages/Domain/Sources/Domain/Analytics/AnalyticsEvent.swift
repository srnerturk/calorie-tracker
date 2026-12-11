/// Product analytics events (analysis §17). Never carries weight, height, age or other health values.
public enum AnalyticsEvent: Equatable, Sendable {
    public enum PaywallSource: String, Sendable {
        case onboarding
        case expired
        case settings
    }

    public enum Permission: String, Sendable {
        case notifications
        case health
    }

    case onboardingStepViewed(step: OnboardingStep, index: Int)
    case onboardingCompleted(goal: Goal, weeklyPaceKg: Double?)
    case planResultViewed
    case paywallViewed(source: PaywallSource)
    case paywallPurchaseTapped(productID: String, hasTrial: Bool)
    case trialStarted(productID: String)
    case subscriptionStarted(productID: String)
    /// Not sent when the user cancels the purchase sheet.
    case purchaseFailed(productID: String, error: String)
    case purchasesRestored(hasAccess: Bool)
    /// `granted` is `nil` when the system does not tell (Apple Health reading).
    case permissionPrompted(Permission, granted: Bool?)

    public var name: String {
        switch self {
        case .onboardingStepViewed: "onboarding_step_viewed"
        case .onboardingCompleted: "onboarding_completed"
        case .planResultViewed: "plan_result_viewed"
        case .paywallViewed: "paywall_viewed"
        case .paywallPurchaseTapped: "paywall_purchase_tapped"
        case .trialStarted: "trial_started"
        case .subscriptionStarted: "subscription_started"
        case .purchaseFailed: "purchase_failed"
        case .purchasesRestored: "purchases_restored"
        case .permissionPrompted: "permission_prompted"
        }
    }

    public var properties: [String: String] {
        switch self {
        case let .onboardingStepViewed(step, index):
            ["step": step.analyticsName, "index": String(index)]
        case let .onboardingCompleted(goal, pace):
            ["goal": goal.analyticsName].merging(pace.map { ["pace": String($0)] } ?? [:]) { first, _ in first }
        case .planResultViewed:
            [:]
        case let .paywallViewed(source):
            ["source": source.rawValue]
        case let .paywallPurchaseTapped(productID, hasTrial):
            ["product_id": productID, "has_trial": String(hasTrial)]
        case let .trialStarted(productID), let .subscriptionStarted(productID):
            ["product_id": productID]
        case let .purchaseFailed(productID, error):
            ["product_id": productID, "error": error]
        case let .purchasesRestored(hasAccess):
            ["has_access": String(hasAccess)]
        case let .permissionPrompted(permission, granted):
            ["permission": permission.rawValue].merging(granted.map { ["granted": String($0)] } ?? [:]) { first, _ in
                first
            }
        }
    }
}

/// Sends product analytics events. The tool is not chosen yet (analysis §20); events only reach the log.
public protocol AnalyticsTracker: Sendable {
    func track(_ event: AnalyticsEvent)
}

private extension Goal {
    var analyticsName: String {
        switch self {
        case .lose: "lose"
        case .maintain: "maintain"
        case .gain: "gain"
        }
    }
}

private extension OnboardingStep {
    var analyticsName: String {
        switch self {
        case .welcome: "welcome"
        case .goal: "goal"
        case .sex: "sex"
        case .birthDate: "birth_date"
        case .height: "height"
        case .currentWeight: "current_weight"
        case .targetWeight: "target_weight"
        case .activity: "activity"
        case .pace: "pace"
        case .exercise: "exercise"
        case .diet: "diet"
        case .obstacles: "obstacles"
        case .howItWorks: "how_it_works"
        case .preparing: "preparing"
        case .planResult: "plan_result"
        }
    }
}
