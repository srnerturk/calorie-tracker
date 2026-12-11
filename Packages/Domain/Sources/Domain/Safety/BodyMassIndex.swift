/// Body mass index: weight relative to height.
public enum BodyMassIndex {
    /// Below this the weight is under the healthy range (analysis §5.3).
    public static let minimumHealthy = 18.5
    /// Upper end of the healthy range. Shown for information only; the analysis sets no rule on it.
    public static let maximumHealthy = 24.9

    public static func value(weightKg: Double, heightCm: Double) -> Double {
        weightKg / squaredHeightM(heightCm)
    }

    /// Whole kilograms whose BMI lies inside the healthy range.
    public static func healthyWeightRangeKg(heightCm: Double) -> ClosedRange<Int> {
        lowestHealthyWholeKg(heightCm: heightCm) ... Int((maximumHealthy * squaredHeightM(heightCm)).rounded(.down))
    }

    /// The smallest whole-kilogram weight at or above BMI 18.5.
    public static func lowestHealthyWholeKg(heightCm: Double) -> Int {
        Int((minimumHealthy * squaredHeightM(heightCm)).rounded(.up))
    }

    private static func squaredHeightM(_ heightCm: Double) -> Double {
        let heightM = heightCm / 100
        return heightM * heightM
    }
}
