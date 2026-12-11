import Launch
import Navigation
import Onboarding
import Paywall
import PermissionsSetup
import Placeholder
import SwiftUI

/// Onboarding → paywall → permission setup → app, as the launch view model decides. View models are created
/// once here, not in `body`, so re-rendering never builds throwaway instances.
struct AppRootView: View {
    private let container: AppContainer
    @State private var launchViewModel: LaunchViewModel
    @State private var onboardingViewModel: OnboardingViewModel
    @State private var paywallViewModel: PaywallViewModel
    @State private var permissionsSetupViewModel: PermissionsSetupViewModel
    @State private var placeholderViewModel: PlaceholderViewModel
    @State private var router = AppRouter()

    init(container: AppContainer) {
        self.container = container
        let launch = container.makeLaunchViewModel()
        let stepFinished: @MainActor () -> Void = { Task { await launch.stepFinished() } }
        _launchViewModel = State(initialValue: launch)
        _onboardingViewModel = State(initialValue: container.makeOnboardingViewModel(onFinished: stepFinished))
        _paywallViewModel = State(initialValue: container.makePaywallViewModel(onAccessGranted: stepFinished))
        _permissionsSetupViewModel = State(
            initialValue: container.makePermissionsSetupViewModel(onFinished: stepFinished)
        )
        _placeholderViewModel = State(initialValue: container.makePlaceholderViewModel())
    }

    var body: some View {
        LaunchView(viewModel: launchViewModel) {
            OnboardingFlowView(viewModel: onboardingViewModel, appName: container.configuration.appName)
        } paywall: {
            PaywallView(viewModel: paywallViewModel, links: container.paywallLinks)
        } permissionsSetup: {
            PermissionsSetupView(viewModel: permissionsSetupViewModel)
        } app: { _ in
            // Read-only mode (expired subscription) arrives with the home screen.
            // Add `.navigationDestination(for: Route.self)` with the first `Route` case.
            NavigationStack(path: $router.path) {
                PlaceholderView(viewModel: placeholderViewModel)
            }
        }
    }
}
