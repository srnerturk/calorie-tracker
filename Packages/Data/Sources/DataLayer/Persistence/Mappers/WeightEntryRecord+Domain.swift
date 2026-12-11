import Domain

extension WeightEntryRecord {
    convenience init(_ entry: WeightEntry) {
        self.init(
            id: entry.id, date: entry.date, weightKg: entry.weightKg, source: entry.source.storageKey,
            healthSampleID: entry.healthSampleID
        )
    }

    func update(from entry: WeightEntry) {
        date = entry.date
        weightKg = entry.weightKg
        source = entry.source.storageKey
        healthSampleID = entry.healthSampleID
    }

    func toDomain() throws -> WeightEntry {
        try WeightEntry(
            id: id, date: date, weightKg: weightKg, source: WeightSource(storageKey: source),
            healthSampleID: healthSampleID
        )
    }
}
