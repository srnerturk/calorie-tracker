import Foundation

/// One logged drink of water (analysis §9.1, §13).
public struct WaterEntry: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var date: Date
    public var amountMl: Int
    /// Identifier of the matching sample in Apple Health, when it was written there.
    public var healthSampleID: UUID?

    public init(id: UUID, date: Date, amountMl: Int, healthSampleID: UUID?) {
        self.id = id
        self.date = date
        self.amountMl = amountMl
        self.healthSampleID = healthSampleID
    }
}
