import Domain

/// A Domain enum stored as a stable string. The strings live here, not on the Domain type, and must never
/// change once shipped: they are what is on users' devices.
protocol StorageKeyed: CaseIterable {
    var storageKey: String { get }
}

extension StorageKeyed {
    init(storageKey: String) throws {
        guard let value = Self.allCases.first(where: { $0.storageKey == storageKey }) else {
            throw StoredValueError.unknownKey(storageKey, type: String(describing: Self.self))
        }
        self = value
    }
}

/// The stored data holds a value this version of the app does not know.
struct StoredValueError: Error, Equatable {
    let key: String
    let type: String

    static func unknownKey(_ key: String, type: String) -> StoredValueError {
        StoredValueError(key: key, type: type)
    }
}

extension Sex: StorageKeyed {
    var storageKey: String {
        switch self {
        case .female: "female"
        case .male: "male"
        }
    }
}

extension UnitSystem: StorageKeyed {
    var storageKey: String {
        switch self {
        case .metric: "metric"
        case .imperial: "imperial"
        }
    }
}

extension Goal: StorageKeyed {
    var storageKey: String {
        switch self {
        case .lose: "lose"
        case .maintain: "maintain"
        case .gain: "gain"
        }
    }
}

extension ActivityLevel: StorageKeyed {
    var storageKey: String {
        switch self {
        case .sedentary: "sedentary"
        case .lightlyActive: "lightlyActive"
        case .moderatelyActive: "moderatelyActive"
        case .veryActive: "veryActive"
        case .extraActive: "extraActive"
        }
    }
}

extension ExerciseFrequency: StorageKeyed {
    var storageKey: String {
        switch self {
        case .none: "none"
        case .oneToTwoDays: "oneToTwoDays"
        case .threeToFourDays: "threeToFourDays"
        case .fivePlusDays: "fivePlusDays"
        }
    }
}

extension DietPreference: StorageKeyed {
    var storageKey: String {
        switch self {
        case .standard: "standard"
        case .vegetarian: "vegetarian"
        case .vegan: "vegan"
        case .pescatarian: "pescatarian"
        }
    }
}

extension Obstacle: StorageKeyed {
    var storageKey: String {
        switch self {
        case .consistency: "consistency"
        case .snacking: "snacking"
        case .time: "time"
        case .motivation: "motivation"
        case .notKnowingWhatToEat: "notKnowingWhatToEat"
        }
    }
}

extension WeightSource: StorageKeyed {
    var storageKey: String {
        switch self {
        case .manual: "manual"
        case .appleHealth: "appleHealth"
        }
    }
}

extension OnboardingStep: StorageKeyed {
    var storageKey: String {
        switch self {
        case .welcome: "welcome"
        case .goal: "goal"
        case .sex: "sex"
        case .birthDate: "birthDate"
        case .height: "height"
        case .currentWeight: "currentWeight"
        case .targetWeight: "targetWeight"
        case .pace: "pace"
        case .activity: "activity"
        case .exercise: "exercise"
        case .diet: "diet"
        case .obstacles: "obstacles"
        case .howItWorks: "howItWorks"
        case .preparing: "preparing"
        case .planResult: "planResult"
        }
    }
}
