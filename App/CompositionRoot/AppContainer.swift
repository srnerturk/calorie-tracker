import DataLayer
import Domain
import Foundation
import Launch
import Onboarding
import Placeholder

/// The single composition root: builds every concrete dependency and hands features their view models.
/// Only this target knows which implementation backs each Domain protocol.
@MainActor
final class AppContainer {
    /// Brand name shown on the welcome screen (`APP_DISPLAY_NAME` in Config/Base.xcconfig).
    let appName: String

    private let profiles: UserProfileRepository
    private let weights: WeightEntryRepository
    private let dailyTargets: DailyTargetsRepository
    private let onboardingDrafts: OnboardingDraftRepository

    /// Throws when the on-device database cannot be opened.
    init(bundle: Bundle = .main) throws {
        let store = try PersistenceStore.onDevice()
        profiles = SwiftDataUserProfileRepository(store: store)
        weights = SwiftDataWeightEntryRepository(store: store)
        dailyTargets = SwiftDataDailyTargetsRepository(store: store)
        onboardingDrafts = UserDefaultsOnboardingDraftRepository()
        appName = bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? ""
    }

    func makeLaunchViewModel() -> LaunchViewModel {
        LaunchViewModel(profiles: profiles)
    }

    func makeOnboardingViewModel(onFinished: @escaping @MainActor () -> Void) -> OnboardingViewModel {
        OnboardingViewModel(
            drafts: onboardingDrafts,
            completeOnboarding: CompleteOnboarding(
                profiles: profiles, weights: weights, targets: dailyTargets, drafts: onboardingDrafts
            ),
            onFinished: onFinished
        )
    }

    func makePlaceholderViewModel() -> PlaceholderViewModel {
        PlaceholderViewModel(targetsRepository: dailyTargets)
    }
}
