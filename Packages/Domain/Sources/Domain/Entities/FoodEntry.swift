import Foundation

/// One logged meal: the items eaten at a time, assigned to a meal (analysis §8, §13).
public struct FoodEntry: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var date: Date
    public var mealType: MealType
    public var source: FoodEntrySource
    /// Small on-device image only; photos are never stored on the server.
    public var thumbnailData: Data?
    public var items: [FoodItem]
    public var isFavorite: Bool
    public let createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID,
        date: Date,
        mealType: MealType,
        source: FoodEntrySource,
        thumbnailData: Data?,
        items: [FoodItem],
        isFavorite: Bool,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.date = date
        self.mealType = mealType
        self.source = source
        self.thumbnailData = thumbnailData
        self.items = items
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Totals are derived from the items, never stored (analysis §13).
    public var totalNutrition: Nutrition {
        items.reduce(.zero) { $0 + $1.nutrition }
    }
}

public enum MealType: Sendable {
    case breakfast
    case lunch
    case dinner
    case snack
}

public enum FoodEntrySource: Sendable {
    case photo
    case text
    case recent
}
