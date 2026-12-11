/// Energy needs from body measurements and activity (analysis §5.2, §6.1, §6.2).
public enum EnergyCalculator {
    /// Mifflin-St Jeor basal metabolic rate in kcal/day. Analysis §6.1.
    public static func basalMetabolicRate(sex: Sex, weightKg: Double, heightCm: Double, ageYears: Int) -> Double {
        let sexConstant: Double = switch sex {
        case .male: 5
        case .female: -161
        }
        return 10 * weightKg + 6.25 * heightCm - 5 * Double(ageYears) + sexConstant
    }

    /// TDEE in kcal/day: BMR times the activity multiplier. Analysis §6.2.
    public static func totalDailyEnergyExpenditure(basalMetabolicRate: Double, activityLevel: ActivityLevel) -> Double {
        basalMetabolicRate * multiplier(for: activityLevel)
    }

    /// Analysis §5.2.
    private static func multiplier(for level: ActivityLevel) -> Double {
        switch level {
        case .sedentary: 1.2
        case .lightlyActive: 1.375
        case .moderatelyActive: 1.55
        case .veryActive: 1.725
        case .extraActive: 1.9
        }
    }
}
