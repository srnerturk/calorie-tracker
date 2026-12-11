import Domain
import Foundation
import Testing

/// Analysis §5.3.
@Suite("OnboardingSafetyRules")
struct OnboardingSafetyRulesTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul") ?? .gmt
        return calendar
    }()

    @Test("Age counts completed years")
    func ageInCompletedYears() throws {
        let birth = try date(1992, 3, 14)

        #expect(try OnboardingSafetyRules.age(birthDate: birth, on: date(2026, 3, 13), calendar: calendar) == 33)
        #expect(try OnboardingSafetyRules.age(birthDate: birth, on: date(2026, 3, 14), calendar: calendar) == 34)
    }

    @Test("Exactly 18 years old is allowed")
    func eighteenIsAllowed() {
        #expect(OnboardingSafetyRules.checkAge(18) == .allowed)
    }

    @Test("17 years old is under the age limit")
    func seventeenIsUnderage() {
        #expect(OnboardingSafetyRules.checkAge(17) == .underage)
    }

    @Test("A target at exactly BMI 18.5 is healthy")
    func targetAtThresholdIsHealthy() {
        #expect(OnboardingSafetyRules.checkTargetWeight(74, heightCm: 200) == .healthy)
    }

    @Test("A target below BMI 18.5 is rejected with the lowest healthy whole-kilogram target")
    func targetBelowThresholdIsRejected() {
        let justBelow = OnboardingSafetyRules.checkTargetWeight(73.9, heightCm: 200)
        let designExample = OnboardingSafetyRules.checkTargetWeight(52, heightCm: 178)

        #expect(justBelow == .belowHealthyBMI(suggestedMinimumKg: 74))
        #expect(designExample == .belowHealthyBMI(suggestedMinimumKg: 59))
    }

    @Test("Losing weight is not advised when the current BMI is below 18.5")
    func losingNotAdvisedWhenUnderweight() {
        #expect(OnboardingSafetyRules.checkGoal(.lose, currentWeightKg: 73.9, heightCm: 200) == .losingWeightNotAdvised)
    }

    @Test("Losing weight is allowed from BMI 18.5")
    func losingAllowedAtThreshold() {
        #expect(OnboardingSafetyRules.checkGoal(.lose, currentWeightKg: 74, heightCm: 200) == .allowed)
    }

    @Test("Maintaining and gaining are always allowed", arguments: [Goal.maintain, .gain])
    func otherGoalsAllowedWhenUnderweight(goal: Goal) {
        #expect(OnboardingSafetyRules.checkGoal(goal, currentWeightKg: 50, heightCm: 200) == .allowed)
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month, day: day)))
    }
}
