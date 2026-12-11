/// Daily water target (analysis §6.6).
public enum WaterTarget {
    private static let millilitersPerKg = 33.0
    private static let highActivityBonusMl = 500.0
    private static let roundingMl = 250.0
    private static let allowedRangeMl = 1500 ... 4000

    public static func milliliters(weightKg: Double, activityLevel: ActivityLevel) -> Int {
        let raw = millilitersPerKg * weightKg + bonus(for: activityLevel)
        let rounded = Int((raw / roundingMl).rounded() * roundingMl)
        return min(max(rounded, allowedRangeMl.lowerBound), allowedRangeMl.upperBound)
    }

    private static func bonus(for level: ActivityLevel) -> Double {
        switch level {
        case .veryActive, .extraActive: highActivityBonusMl
        case .sedentary, .lightlyActive, .moderatelyActive: 0
        }
    }
}
