/// Daily protein, carbohydrate and fat targets in grams.
public struct MacroTargets: Equatable, Sendable {
    public let proteinG: Int
    public let carbsG: Int
    public let fatG: Int

    public init(proteinG: Int, carbsG: Int, fatG: Int) {
        self.proteinG = proteinG
        self.carbsG = carbsG
        self.fatG = fatG
    }
}

/// Splits a calorie target into macro grams by goal (analysis §6.5).
public enum MacroSplit {
    private static let kcalPerGramProteinOrCarbs = 4.0
    private static let kcalPerGramFat = 9.0
    private static let gramRounding = 5.0

    public static func grams(forCalories calories: Int, goal: Goal) -> MacroTargets {
        let share = shares(for: goal)
        let kcal = Double(calories)
        return MacroTargets(
            proteinG: roundedGrams(kcal * share.protein / kcalPerGramProteinOrCarbs),
            carbsG: roundedGrams(kcal * share.carbs / kcalPerGramProteinOrCarbs),
            fatG: roundedGrams(kcal * share.fat / kcalPerGramFat)
        )
    }

    /// Analysis §6.5.
    private static func shares(for goal: Goal) -> EnergyShares {
        switch goal {
        case .lose: EnergyShares(protein: 0.30, carbs: 0.40, fat: 0.30)
        case .maintain, .gain: EnergyShares(protein: 0.25, carbs: 0.50, fat: 0.25)
        }
    }

    private static func roundedGrams(_ grams: Double) -> Int {
        Int((grams / gramRounding).rounded() * gramRounding)
    }
}

/// Fraction of daily energy from each macro.
private struct EnergyShares {
    let protein: Double
    let carbs: Double
    let fat: Double
}
