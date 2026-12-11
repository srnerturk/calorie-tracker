import DesignSystem
import Domain
import SwiftUI

// Domain holds no user-facing text; each option's title, description and icon live here.

extension Goal {
    var title: Text {
        switch self {
        case .lose: Text("onboarding.goal.lose.title", bundle: .module)
        case .maintain: Text("onboarding.goal.maintain.title", bundle: .module)
        case .gain: Text("onboarding.goal.gain.title", bundle: .module)
        }
    }

    var subtitle: Text {
        switch self {
        case .lose: Text("onboarding.goal.lose.subtitle", bundle: .module)
        case .maintain: Text("onboarding.goal.maintain.subtitle", bundle: .module)
        case .gain: Text("onboarding.goal.gain.subtitle", bundle: .module)
        }
    }

    var systemImage: String {
        switch self {
        case .lose: "arrow.down"
        case .maintain: "equal"
        case .gain: "arrow.up"
        }
    }

    var iconColors: (foreground: AppColor, background: AppColor) {
        switch self {
        case .lose: (.accent, .accentSoft)
        case .maintain: (.water, .waterSoft)
        case .gain: (.protein, .proteinSoft)
        }
    }
}

extension Sex {
    var title: Text {
        switch self {
        case .female: Text("onboarding.sex.female", bundle: .module)
        case .male: Text("onboarding.sex.male", bundle: .module)
        }
    }

    var iconBackground: AppColor {
        switch self {
        case .female: .fatSoft
        case .male: .waterSoft
        }
    }
}

extension ActivityLevel {
    var title: Text {
        switch self {
        case .sedentary: Text("onboarding.activity.sedentary.title", bundle: .module)
        case .lightlyActive: Text("onboarding.activity.lightlyActive.title", bundle: .module)
        case .moderatelyActive: Text("onboarding.activity.moderatelyActive.title", bundle: .module)
        case .veryActive: Text("onboarding.activity.veryActive.title", bundle: .module)
        case .extraActive: Text("onboarding.activity.extraActive.title", bundle: .module)
        }
    }

    var subtitle: Text {
        switch self {
        case .sedentary: Text("onboarding.activity.sedentary.subtitle", bundle: .module)
        case .lightlyActive: Text("onboarding.activity.lightlyActive.subtitle", bundle: .module)
        case .moderatelyActive: Text("onboarding.activity.moderatelyActive.subtitle", bundle: .module)
        case .veryActive: Text("onboarding.activity.veryActive.subtitle", bundle: .module)
        case .extraActive: Text("onboarding.activity.extraActive.subtitle", bundle: .module)
        }
    }

    /// 0…1 fill of the signal-bars icon.
    var intensity: Double {
        let levels = Self.allCases
        let index = levels.firstIndex(of: self) ?? 0
        return Double(index) / Double(levels.count - 1)
    }
}

extension ExerciseFrequency {
    var value: Text {
        switch self {
        case .none: Text("onboarding.exercise.none", bundle: .module)
        case .oneToTwoDays: Text("onboarding.exercise.oneToTwo", bundle: .module)
        case .threeToFourDays: Text("onboarding.exercise.threeToFour", bundle: .module)
        case .fivePlusDays: Text("onboarding.exercise.fivePlus", bundle: .module)
        }
    }
}

extension DietPreference {
    var title: Text {
        switch self {
        case .standard: Text("onboarding.diet.standard.title", bundle: .module)
        case .vegetarian: Text("onboarding.diet.vegetarian.title", bundle: .module)
        case .vegan: Text("onboarding.diet.vegan.title", bundle: .module)
        case .pescatarian: Text("onboarding.diet.pescatarian.title", bundle: .module)
        }
    }

    var subtitle: Text {
        switch self {
        case .standard: Text("onboarding.diet.standard.subtitle", bundle: .module)
        case .vegetarian: Text("onboarding.diet.vegetarian.subtitle", bundle: .module)
        case .vegan: Text("onboarding.diet.vegan.subtitle", bundle: .module)
        case .pescatarian: Text("onboarding.diet.pescatarian.subtitle", bundle: .module)
        }
    }

    var systemImage: String {
        switch self {
        case .standard: "fork.knife"
        case .vegetarian: "carrot"
        case .vegan: "leaf"
        case .pescatarian: "fish"
        }
    }
}

extension Obstacle {
    var title: Text {
        switch self {
        case .consistency: Text("onboarding.obstacles.consistency", bundle: .module)
        case .snacking: Text("onboarding.obstacles.snacking", bundle: .module)
        case .time: Text("onboarding.obstacles.time", bundle: .module)
        case .motivation: Text("onboarding.obstacles.motivation", bundle: .module)
        case .notKnowingWhatToEat: Text("onboarding.obstacles.notKnowingWhatToEat", bundle: .module)
        }
    }
}
