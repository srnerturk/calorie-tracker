import Launch
import Navigation
import Onboarding
import Placeholder
import SwiftUI

/// Onboarding until a profile exists, then the main navigation stack. View models are created once here,
/// not in `body`, so re-rendering never builds throwaway instances.
struct AppRootView: View {
    private let container: AppContainer
    @State private var launchViewModel: LaunchViewModel
    @State private var onboardingViewModel: OnboardingViewModel
    @State private var placeholderViewModel: PlaceholderViewModel
    @State private var router = AppRouter()

    init(container: AppContainer) {
        self.container = container
        let launch = container.makeLaunchViewModel()
        _launchViewModel = State(initialValue: launch)
        _onboardingViewModel = State(initialValue: container.makeOnboardingViewModel { launch.onboardingFinished() })
        _placeholderViewModel = State(initialValue: container.makePlaceholderViewModel())
    }

    var body: some View {
        LaunchView(viewModel: launchViewModel) {
            OnboardingFlowView(viewModel: onboardingViewModel, appName: container.appName)
        } app: {
            // Add `.navigationDestination(for: Route.self)` with the first `Route` case.
            NavigationStack(path: $router.path) {
                PlaceholderView(viewModel: placeholderViewModel)
            }
        }
    }
}
