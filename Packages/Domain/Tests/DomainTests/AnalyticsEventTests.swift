import Domain
import Testing

/// Analysis §17: event names and properties are a contract with the analytics tool.
@Suite("AnalyticsEvent")
struct AnalyticsEventTests {
    struct Contract: Sendable, CustomTestStringConvertible {
        let event: AnalyticsEvent
        let name: String
        let properties: [String: String]

        var testDescription: String {
            name
        }
    }

    static let contracts: [Contract] = [
        Contract(
            event: .onboardingStepViewed(step: .currentWeight, index: 5), name: "onboarding_step_viewed",
            properties: ["step": "current_weight", "index": "5"]
        ),
        Contract(
            event: .onboardingCompleted(goal: .lose, weeklyPaceKg: 0.5), name: "onboarding_completed",
            properties: ["goal": "lose", "pace": "0.5"]
        ),
        Contract(
            event: .onboardingCompleted(goal: .maintain, weeklyPaceKg: nil), name: "onboarding_completed",
            properties: ["goal": "maintain"]
        ),
        Contract(event: .planResultViewed, name: "plan_result_viewed", properties: [:]),
        Contract(
            event: .paywallViewed(source: .onboarding),
            name: "paywall_viewed",
            properties: ["source": "onboarding"]
        ),
        Contract(
            event: .paywallPurchaseTapped(productID: "p.yearly", hasTrial: true), name: "paywall_purchase_tapped",
            properties: ["product_id": "p.yearly", "has_trial": "true"]
        ),
        Contract(
            event: .trialStarted(productID: "p.yearly"),
            name: "trial_started",
            properties: ["product_id": "p.yearly"]
        ),
        Contract(
            event: .subscriptionStarted(productID: "p.weekly"), name: "subscription_started",
            properties: ["product_id": "p.weekly"]
        ),
        Contract(
            event: .purchaseFailed(productID: "p.weekly", error: "network"), name: "purchase_failed",
            properties: ["product_id": "p.weekly", "error": "network"]
        ),
        Contract(
            event: .purchasesRestored(hasAccess: false), name: "purchases_restored", properties: ["has_access": "false"]
        ),
        Contract(
            event: .permissionPrompted(.notifications, granted: true), name: "permission_prompted",
            properties: ["permission": "notifications", "granted": "true"]
        ),
        Contract(
            event: .permissionPrompted(.health, granted: nil), name: "permission_prompted",
            properties: ["permission": "health"]
        ),
    ]

    @Test("Names and properties follow the analysis", arguments: contracts)
    func contract(_ contract: Contract) {
        #expect(contract.event.name == contract.name)
        #expect(contract.event.properties == contract.properties)
    }
}
