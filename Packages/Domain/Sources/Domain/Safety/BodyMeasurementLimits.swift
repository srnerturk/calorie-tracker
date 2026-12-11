/// Accepted input ranges for body measurements (analysis §5.1, screens 5–7).
public enum BodyMeasurementLimits {
    public static let heightCm: ClosedRange<Double> = 120 ... 230
    /// Applies to both current and target weight.
    public static let weightKg: ClosedRange<Double> = 35 ... 300
}
