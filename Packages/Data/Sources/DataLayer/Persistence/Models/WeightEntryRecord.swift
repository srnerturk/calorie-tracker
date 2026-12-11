import Foundation
import SwiftData

@Model
final class WeightEntryRecord {
    @Attribute(.unique) var id: UUID
    var date: Date
    var weightKg: Double
    var source: String
    var healthSampleID: UUID?

    init(id: UUID, date: Date, weightKg: Double, source: String, healthSampleID: UUID?) {
        self.id = id
        self.date = date
        self.weightKg = weightKg
        self.source = source
        self.healthSampleID = healthSampleID
    }
}
