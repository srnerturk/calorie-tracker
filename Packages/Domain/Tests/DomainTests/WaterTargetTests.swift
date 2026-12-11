import Domain
import Testing

/// Analysis §6.6.
@Suite("WaterTarget")
struct WaterTargetTests {
    @Test("33 ml per kg, rounded to the nearest 250 ml")
    func perKilogramRounded() {
        #expect(WaterTarget.milliliters(weightKg: 82, activityLevel: .moderatelyActive) == 2750) // 2706
        #expect(WaterTarget.milliliters(weightKg: 70, activityLevel: .sedentary) == 2250) // 2310
    }

    @Test("Very and extra active add 500 ml", arguments: [ActivityLevel.veryActive, .extraActive])
    func highActivityAddsWater(level: ActivityLevel) {
        #expect(WaterTarget.milliliters(weightKg: 82, activityLevel: level) == 3250) // 3206
    }

    @Test("Lower activity levels add nothing", arguments: [ActivityLevel.sedentary, .lightlyActive, .moderatelyActive])
    func lowerActivityAddsNothing(level: ActivityLevel) {
        #expect(WaterTarget.milliliters(weightKg: 82, activityLevel: level) == 2750)
    }

    @Test("Never below 1500 ml")
    func clampedToMinimum() {
        #expect(WaterTarget.milliliters(weightKg: 40, activityLevel: .sedentary) == 1500) // 1320
    }

    @Test("Never above 4000 ml")
    func clampedToMaximum() {
        #expect(WaterTarget.milliliters(weightKg: 120, activityLevel: .extraActive) == 4000) // 4460
    }
}
