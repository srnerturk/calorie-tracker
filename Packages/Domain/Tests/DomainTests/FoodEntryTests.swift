import Domain
import Foundation
import Testing

@Suite("FoodEntry")
struct FoodEntryTests {
    @Test("Totals are the sum of its items' nutrition")
    func totalsSumItems() {
        let entry = makeEntry(items: [
            makeItem(nutrition: Nutrition(calories: 180, proteinG: 10, carbsG: 26, fatG: 4)),
            makeItem(nutrition: Nutrition(calories: 75, proteinG: 6.5, carbsG: 0.5, fatG: 5)),
        ])

        #expect(entry.totalNutrition == Nutrition(calories: 255, proteinG: 16.5, carbsG: 26.5, fatG: 9))
    }

    @Test("An entry without items has zero totals")
    func emptyEntryHasZeroTotals() {
        let entry = makeEntry(items: [])

        #expect(entry.totalNutrition == .zero)
    }

    private func makeEntry(items: [FoodItem]) -> FoodEntry {
        let now = Date(timeIntervalSince1970: 0)
        return FoodEntry(
            id: UUID(),
            date: now,
            mealType: .lunch,
            source: .photo,
            thumbnailData: nil,
            items: items,
            isFavorite: false,
            createdAt: now,
            updatedAt: now
        )
    }

    private func makeItem(nutrition: Nutrition) -> FoodItem {
        FoodItem(
            id: UUID(),
            name: "Mercimek çorbası",
            grams: 250,
            unitLabel: "kase",
            unitCount: 1,
            nutrition: nutrition,
            confidence: 0.85,
            isUserEdited: false
        )
    }
}
