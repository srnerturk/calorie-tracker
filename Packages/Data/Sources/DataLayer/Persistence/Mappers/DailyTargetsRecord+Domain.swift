import Domain

extension DailyTargetsRecord {
    convenience init(_ targets: DailyTargets) {
        self.init(
            id: targets.id, effectiveFrom: targets.effectiveFrom, calories: targets.calories,
            proteinG: targets.proteinG, carbsG: targets.carbsG, fatG: targets.fatG, waterMl: targets.waterMl,
            isManualOverride: targets.isManualOverride
        )
    }

    func toDomain() -> DailyTargets {
        DailyTargets(
            id: id, effectiveFrom: effectiveFrom, calories: calories, proteinG: proteinG, carbsG: carbsG,
            fatG: fatG, waterMl: waterMl, isManualOverride: isManualOverride
        )
    }
}
