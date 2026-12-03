/// Energy and macronutrient amounts of a food or a sum of foods.
public struct Nutrition: Equatable, Sendable {
    public static let zero = Nutrition(calories: 0, proteinG: 0, carbsG: 0, fatG: 0)

    public var calories: Double
    public var proteinG: Double
    public var carbsG: Double
    public var fatG: Double

    public init(calories: Double, proteinG: Double, carbsG: Double, fatG: Double) {
        self.calories = calories
        self.proteinG = proteinG
        self.carbsG = carbsG
        self.fatG = fatG
    }

    public static func + (lhs: Nutrition, rhs: Nutrition) -> Nutrition {
        Nutrition(
            calories: lhs.calories + rhs.calories,
            proteinG: lhs.proteinG + rhs.proteinG,
            carbsG: lhs.carbsG + rhs.carbsG,
            fatG: lhs.fatG + rhs.fatG
        )
    }
}
