import Domain
import Foundation

enum Fixtures {
    static let referenceDate = Date(timeIntervalSince1970: 1_796_000_000)

    static func date(daysFromReference days: Double) -> Date {
        referenceDate.addingTimeInterval(days * 86400)
    }

    static func profile(id: UUID = UUID(), goal: Goal = .lose, obstacles: Set<Obstacle> = [.snacking]) -> UserProfile {
        UserProfile(
            id: id, sex: .female, birthDate: date(daysFromReference: -12000), heightCm: 165.5, unitSystem: .imperial,
            goal: goal, targetWeightKg: goal == .maintain ? nil : 60.5, weeklyPaceKg: goal == .maintain ? nil : 0.25,
            activityLevel: .lightlyActive, exerciseFrequency: .threeToFourDays, dietPreference: .pescatarian,
            obstacles: obstacles, createdAt: referenceDate, updatedAt: referenceDate
        )
    }

    static func weight(_ weightKg: Double, daysFromReference days: Double, id: UUID = UUID()) -> WeightEntry {
        WeightEntry(
            id: id,
            date: date(daysFromReference: days),
            weightKg: weightKg,
            source: .manual,
            healthSampleID: nil
        )
    }

    static func targets(calories: Int, effectiveDaysFromReference days: Double) -> DailyTargets {
        DailyTargets(
            id: UUID(), effectiveFrom: date(daysFromReference: days), calories: calories,
            proteinG: 140, carbsG: 185, fatG: 60, waterMl: 2500, isManualOverride: false
        )
    }
}
