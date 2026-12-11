import Domain

extension UserProfileRecord {
    convenience init(_ profile: UserProfile) {
        self.init(
            id: profile.id,
            sex: profile.sex.storageKey,
            birthDate: profile.birthDate,
            heightCm: profile.heightCm,
            unitSystem: profile.unitSystem.storageKey,
            goal: profile.goal.storageKey,
            targetWeightKg: profile.targetWeightKg,
            weeklyPaceKg: profile.weeklyPaceKg,
            activityLevel: profile.activityLevel.storageKey,
            exerciseFrequency: profile.exerciseFrequency.storageKey,
            dietPreference: profile.dietPreference.storageKey,
            obstacles: profile.obstacles.map(\.storageKey).sorted(),
            createdAt: profile.createdAt,
            updatedAt: profile.updatedAt
        )
    }

    func update(from profile: UserProfile) {
        sex = profile.sex.storageKey
        birthDate = profile.birthDate
        heightCm = profile.heightCm
        unitSystem = profile.unitSystem.storageKey
        goal = profile.goal.storageKey
        targetWeightKg = profile.targetWeightKg
        weeklyPaceKg = profile.weeklyPaceKg
        activityLevel = profile.activityLevel.storageKey
        exerciseFrequency = profile.exerciseFrequency.storageKey
        dietPreference = profile.dietPreference.storageKey
        obstacles = profile.obstacles.map(\.storageKey).sorted()
        createdAt = profile.createdAt
        updatedAt = profile.updatedAt
    }

    func toDomain() throws -> UserProfile {
        try UserProfile(
            id: id,
            sex: Sex(storageKey: sex),
            birthDate: birthDate,
            heightCm: heightCm,
            unitSystem: UnitSystem(storageKey: unitSystem),
            goal: Goal(storageKey: goal),
            targetWeightKg: targetWeightKg,
            weeklyPaceKg: weeklyPaceKg,
            activityLevel: ActivityLevel(storageKey: activityLevel),
            exerciseFrequency: ExerciseFrequency(storageKey: exerciseFrequency),
            dietPreference: DietPreference(storageKey: dietPreference),
            obstacles: Set(obstacles.map(Obstacle.init(storageKey:))),
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
