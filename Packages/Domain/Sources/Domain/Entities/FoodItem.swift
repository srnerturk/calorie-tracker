import Foundation

/// A single food detected in, or added to, a ``FoodEntry`` (analysis §8.2, §13).
public struct FoodItem: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var grams: Double
    /// Household measure such as "kase" or "dilim", when the estimate has one.
    public var unitLabel: String?
    public var unitCount: Double?
    public var nutrition: Nutrition
    /// Model confidence in 0...1; `nil` for items the user typed or picked from recents.
    public var confidence: Double?
    public var isUserEdited: Bool

    public init(
        id: UUID,
        name: String,
        grams: Double,
        unitLabel: String?,
        unitCount: Double?,
        nutrition: Nutrition,
        confidence: Double?,
        isUserEdited: Bool
    ) {
        self.id = id
        self.name = name
        self.grams = grams
        self.unitLabel = unitLabel
        self.unitCount = unitCount
        self.nutrition = nutrition
        self.confidence = confidence
        self.isUserEdited = isUserEdited
    }
}
