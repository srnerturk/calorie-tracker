import Domain
import Foundation

/// Keeps the unfinished onboarding as JSON in `UserDefaults`: small, short-lived data that needs no schema.
/// Holds the suite name rather than a `UserDefaults` instance, which is not `Sendable`.
public struct UserDefaultsOnboardingDraftRepository: OnboardingDraftRepository {
    private let suiteName: String?
    private let key = "onboarding.draft"

    /// `suiteName` `nil` uses the app's standard defaults.
    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    private var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    public func loadDraft() async throws -> OnboardingDraft? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try JSONDecoder().decode(OnboardingDraftDTO.self, from: data).toDomain()
    }

    public func saveDraft(_ draft: OnboardingDraft) async throws {
        try defaults.set(JSONEncoder().encode(OnboardingDraftDTO(draft)), forKey: key)
    }

    public func clearDraft() async throws {
        defaults.removeObject(forKey: key)
    }
}

/// Stored shape of a draft. Enums are stored by their ``StorageKeyed`` key.
private struct OnboardingDraftDTO: Codable {
    var currentStep: String
    var goal: String?
    var sex: String?
    var birthDate: Date?
    var heightCm: Double?
    var currentWeightKg: Double?
    var targetWeightKg: Double?
    var weeklyPaceKg: Double?
    var activityLevel: String?
    var exerciseFrequency: String?
    var dietPreference: String?
    var obstacles: [String]
    var unitSystem: String

    init(_ draft: OnboardingDraft) {
        let answers = draft.answers
        currentStep = draft.currentStep.storageKey
        goal = answers.goal?.storageKey
        sex = answers.sex?.storageKey
        birthDate = answers.birthDate
        heightCm = answers.heightCm
        currentWeightKg = answers.currentWeightKg
        targetWeightKg = answers.targetWeightKg
        weeklyPaceKg = answers.weeklyPaceKg
        activityLevel = answers.activityLevel?.storageKey
        exerciseFrequency = answers.exerciseFrequency?.storageKey
        dietPreference = answers.dietPreference?.storageKey
        obstacles = answers.obstacles.map(\.storageKey).sorted()
        unitSystem = answers.unitSystem.storageKey
    }

    func toDomain() throws -> OnboardingDraft {
        let answers = try OnboardingAnswers(
            goal: goal.map(Goal.init(storageKey:)),
            sex: sex.map(Sex.init(storageKey:)),
            birthDate: birthDate,
            heightCm: heightCm,
            currentWeightKg: currentWeightKg,
            targetWeightKg: targetWeightKg,
            weeklyPaceKg: weeklyPaceKg,
            activityLevel: activityLevel.map(ActivityLevel.init(storageKey:)),
            exerciseFrequency: exerciseFrequency.map(ExerciseFrequency.init(storageKey:)),
            dietPreference: dietPreference.map(DietPreference.init(storageKey:)),
            obstacles: Set(obstacles.map(Obstacle.init(storageKey:))),
            unitSystem: UnitSystem(storageKey: unitSystem)
        )
        return try OnboardingDraft(answers: answers, currentStep: OnboardingStep(storageKey: currentStep))
    }
}
