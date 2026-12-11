import Foundation

/// One body-weight measurement (analysis §9.2, §13). The latest entry is the user's current weight.
public struct WeightEntry: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var date: Date
    public var weightKg: Double
    public var source: WeightSource
    /// Identifier of the matching sample in Apple Health, when read from or written there.
    public var healthSampleID: UUID?

    public init(id: UUID, date: Date, weightKg: Double, source: WeightSource, healthSampleID: UUID?) {
        self.id = id
        self.date = date
        self.weightKg = weightKg
        self.source = source
        self.healthSampleID = healthSampleID
    }
}

public enum WeightSource: CaseIterable, Sendable {
    case manual
    case appleHealth
}
