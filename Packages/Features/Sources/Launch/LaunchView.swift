import DesignSystem
import SwiftUI

/// Shows onboarding, the paywall, the permission setup or the app, as ``LaunchViewModel`` decides.
public struct LaunchView<Onboarding: View, Paywall: View, Setup: View, App: View>: View {
    @State private var viewModel: LaunchViewModel
    private let onboarding: () -> Onboarding
    private let paywall: () -> Paywall
    private let permissionsSetup: () -> Setup
    private let app: (_ isReadOnly: Bool) -> App

    public init(
        viewModel: LaunchViewModel,
        @ViewBuilder onboarding: @escaping () -> Onboarding,
        @ViewBuilder paywall: @escaping () -> Paywall,
        @ViewBuilder permissionsSetup: @escaping () -> Setup,
        @ViewBuilder app: @escaping (_ isReadOnly: Bool) -> App
    ) {
        _viewModel = State(initialValue: viewModel)
        self.onboarding = onboarding
        self.paywall = paywall
        self.permissionsSetup = permissionsSetup
        self.app = app
    }

    public var body: some View {
        ZStack {
            AppColor.background.color.ignoresSafeArea()
            switch viewModel.state {
            case .loading:
                ProgressView().tint(AppColor.accent.color)
            case .onboarding:
                onboarding()
            case .paywall:
                paywall()
            case .permissionsSetup:
                permissionsSetup()
            case let .app(isReadOnly):
                app(isReadOnly)
            case .failed:
                LaunchFailureView { Task { await viewModel.load() } }
            }
        }
        .animation(.default, value: viewModel.state)
        .task { await viewModel.load() }
    }
}

/// The user's data could not be opened. Nothing is deleted; `retry`, when given, tries again.
public struct LaunchFailureView: View {
    private let retry: (() -> Void)?

    public init(retry: (() -> Void)? = nil) {
        self.retry = retry
    }

    public var body: some View {
        VStack(spacing: Spacing.m) {
            Text("launch.failed.title", bundle: .module)
                .typography(.title2)
                .foregroundStyle(AppColor.textPrimary.color)
            Text("launch.failed.message", bundle: .module)
                .typography(.body)
                .foregroundStyle(AppColor.textSecondary.color)
            if let retry {
                Button(action: retry) { Text("launch.failed.retry", bundle: .module) }
                    .buttonStyle(.primary)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Spacing.onboardingScreenMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background.color.ignoresSafeArea())
    }
}
