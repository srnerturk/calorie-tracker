import Domain
import Testing

/// Analysis §5.2, §6.1, §6.2.
@Suite("EnergyCalculator")
struct EnergyCalculatorTests {
    @Test("Mifflin-St Jeor for a man: 10·kg + 6.25·cm − 5·age + 5")
    func basalMetabolicRateForMen() {
        let bmr = EnergyCalculator.basalMetabolicRate(sex: .male, weightKg: 82, heightCm: 178, ageYears: 34)

        #expect(bmr == 1767.5)
    }

    @Test("Mifflin-St Jeor for a woman: 10·kg + 6.25·cm − 5·age − 161")
    func basalMetabolicRateForWomen() {
        let bmr = EnergyCalculator.basalMetabolicRate(sex: .female, weightKg: 82, heightCm: 178, ageYears: 34)

        #expect(bmr == 1601.5)
    }

    @Test(
        "Daily energy expenditure is BMR times the activity multiplier",
        arguments: [
            (ActivityLevel.sedentary, 1.2),
            (.lightlyActive, 1.375),
            (.moderatelyActive, 1.55),
            (.veryActive, 1.725),
            (.extraActive, 1.9),
        ]
    )
    func totalDailyEnergyExpenditure(level: ActivityLevel, multiplier: Double) {
        let tdee = EnergyCalculator.totalDailyEnergyExpenditure(basalMetabolicRate: 1600, activityLevel: level)

        #expect(abs(tdee - 1600 * multiplier) < 0.000_1)
    }
}
