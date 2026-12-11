@testable import DataLayer
import Foundation
import HealthKit
import Testing

@Suite("TrialReminderRequest")
struct TrialReminderRequestTests {
    @Test("Fires once at the given minute in the user's calendar, replacing any earlier trial reminder")
    func request() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul") ?? .gmt
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 10)))

        let trigger = TrialReminderRequest.triggerComponents(at: date, calendar: calendar)

        #expect(TrialReminderRequest.identifier == "trial-end-reminder")
        #expect(trigger.year == 2026 && trigger.month == 12 && trigger.day == 16)
        #expect(trigger.hour == 10 && trigger.minute == 0)
    }
}

@Suite("InstallationID")
struct InstallationIDTests {
    @Test("Created once, then the same identifier every time")
    func createdOnce() throws {
        let store = InMemorySecureStore()

        let first = try InstallationID.resolve(using: store)
        let second = try InstallationID.resolve(using: store)

        #expect(first == second)
        #expect(UUID(uuidString: first) != nil)
    }

    @Test("An identifier already stored is kept")
    func keepsStored() throws {
        let store = InMemorySecureStore()
        try store.write("existing", forKey: InstallationID.key)

        #expect(try InstallationID.resolve(using: store) == "existing")
    }
}

@Suite("SetupProgress")
struct SetupProgressTests {
    @Test("Permission setup is pending until marked completed")
    func marksCompleted() async {
        let repository = UserDefaultsSetupProgressRepository(suiteName: "test.\(UUID().uuidString)")
        #expect(await !repository.hasCompletedPermissionsSetup())

        await repository.markPermissionsSetupCompleted()

        #expect(await repository.hasCompletedPermissionsSetup())
    }
}

/// Analysis §15: only these types are requested.
@Suite("HealthKitAuthorization")
struct HealthKitAuthorizationTests {
    @Test("Reads weight only")
    func readTypes() {
        #expect(HealthKitAuthorizationService.readIdentifiers == [.bodyMass])
    }

    @Test("Writes weight, water, energy and macros")
    func shareTypes() {
        #expect(Set(HealthKitAuthorizationService.shareIdentifiers) == [
            .bodyMass, .dietaryWater, .dietaryEnergyConsumed, .dietaryProtein, .dietaryCarbohydrates, .dietaryFatTotal,
        ])
    }
}

private final class InMemorySecureStore: SecureValueStore, @unchecked Sendable {
    private var values: [String: String] = [:]

    func read(key: String) throws -> String? {
        values[key]
    }

    func write(_ value: String, forKey key: String) throws {
        values[key] = value
    }
}
