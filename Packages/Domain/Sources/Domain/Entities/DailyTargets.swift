import Foundation

/// The daily calorie, macro and water goals, versioned by `effectiveFrom` so past days keep
/// the targets that applied to them (analysis §6, §13).
public struct DailyTargets: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var effectiveFrom: Date
    public var calories: Int
    public var proteinG: Int
    public var carbsG: Int
    public var fatG: Int
    public var waterMl: Int
    /// `true` when the user edited the targets by hand in settings (analysis §12).
    public var isManualOverride: Bool

    public init(
        id: UUID,
        effectiveFrom: Date,
        calories: Int,
        proteinG: Int,
        carbsG: Int,
        fatG: Int,
        waterMl: Int,
        isManualOverride: Bool
    ) {
        self.id = id
        self.effectiveFrom = effectiveFrom
        self.calories = calories
        self.proteinG = proteinG
        self.carbsG = carbsG
        self.fatG = fatG
        self.waterMl = waterMl
        self.isManualOverride = isManualOverride
    }
}
