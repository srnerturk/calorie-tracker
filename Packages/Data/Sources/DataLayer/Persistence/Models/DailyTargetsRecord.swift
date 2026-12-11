import Foundation
import SwiftData

@Model
final class DailyTargetsRecord {
    @Attribute(.unique) var id: UUID
    var effectiveFrom: Date
    var calories: Int
    var proteinG: Int
    var carbsG: Int
    var fatG: Int
    var waterMl: Int
    var isManualOverride: Bool

    init(
        id: UUID, effectiveFrom: Date, calories: Int, proteinG: Int, carbsG: Int, fatG: Int, waterMl: Int,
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
