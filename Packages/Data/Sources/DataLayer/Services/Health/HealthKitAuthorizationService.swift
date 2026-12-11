import Domain
import HealthKit

/// Requests Apple Health access for the data in analysis §15 and nothing more.
public struct HealthKitAuthorizationService: HealthAuthorizationService {
    /// Analysis §15: weight is read.
    static let readIdentifiers: [HKQuantityTypeIdentifier] = [.bodyMass]
    /// Analysis §15: weight, water and each entry's energy and macros are written.
    static let shareIdentifiers: [HKQuantityTypeIdentifier] = [
        .bodyMass, .dietaryWater, .dietaryEnergyConsumed, .dietaryProtein, .dietaryCarbohydrates, .dietaryFatTotal,
    ]

    public init() {}

    public var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    public func requestAuthorization() async {
        let share = Set(Self.shareIdentifiers.map { HKQuantityType($0) as HKSampleType })
        let read = Set(Self.readIdentifiers.map { HKQuantityType($0) as HKObjectType })
        // Denial or failure is fine: features that use Apple Health check access when they need it (§19).
        try? await HKHealthStore().requestAuthorization(toShare: share, read: read)
    }
}
