import Foundation
import SwiftData

@Model
final class UserProfileRecord {
    @Attribute(.unique) var id: UUID
    var sex: String
    var birthDate: Date
    var heightCm: Double
    var unitSystem: String
    var goal: String
    var targetWeightKg: Double?
    var weeklyPaceKg: Double?
    var activityLevel: String
    var exerciseFrequency: String
    var dietPreference: String
    var obstacles: [String]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID, sex: String, birthDate: Date, heightCm: Double, unitSystem: String, goal: String,
        targetWeightKg: Double?, weeklyPaceKg: Double?, activityLevel: String, exerciseFrequency: String,
        dietPreference: String, obstacles: [String], createdAt: Date, updatedAt: Date
    ) {
        self.id = id
        self.sex = sex
        self.birthDate = birthDate
        self.heightCm = heightCm
        self.unitSystem = unitSystem
        self.goal = goal
        self.targetWeightKg = targetWeightKg
        self.weeklyPaceKg = weeklyPaceKg
        self.activityLevel = activityLevel
        self.exerciseFrequency = exerciseFrequency
        self.dietPreference = dietPreference
        self.obstacles = obstacles
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
