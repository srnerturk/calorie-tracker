/// The lowest daily calorie target the app ever sets, including manual edits (analysis §6.4, §12, §19).
/// Product defaults awaiting dietitian review (analysis §5.3).
public enum MinimumCalorieFloor {
    /// Analysis §6.4.
    public static func calories(for sex: Sex) -> Int {
        switch sex {
        case .female: 1200
        case .male: 1500
        }
    }
}
