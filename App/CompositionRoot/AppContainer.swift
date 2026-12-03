import Domain
import Placeholder

/// The single composition root: builds every concrete dependency and hands features their view models.
/// Only this target knows which implementation backs each Domain protocol.
@MainActor
final class AppContainer {
    private let dailyTargetsRepository: DailyTargetsRepository

    init() {
        dailyTargetsRepository = UnconfiguredDailyTargetsRepository()
    }

    func makePlaceholderViewModel() -> PlaceholderViewModel {
        PlaceholderViewModel(targetsRepository: dailyTargetsRepository)
    }
}
