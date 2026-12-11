import DesignSystem
import SwiftUI

/// Notification, then Apple Health permission, once after the first purchase (analysis §5.1, screens 17–18).
public struct PermissionsSetupView: View {
    @State private var viewModel: PermissionsSetupViewModel

    public init(viewModel: PermissionsSetupViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        Group {
            switch viewModel.step {
            case .notifications: NotificationPermissionScreen(viewModel: viewModel)
            case .health: HealthPermissionScreen(viewModel: viewModel)
            }
        }
        .transition(.push(from: .trailing))
        .animation(.default, value: viewModel.step)
        .task { await viewModel.start() }
    }
}

/// Shared layout: illustration, title, message, details, primary action and "Not now".
struct PermissionScreen<Illustration: View, Details: View>: View {
    let viewModel: PermissionsSetupViewModel
    let title: Text
    let message: Text
    let primaryTitle: Text
    let primaryAction: () async -> Void
    @ViewBuilder let illustration: Illustration
    @ViewBuilder let details: Details

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    illustration
                        .frame(maxWidth: .infinity)
                        .padding(.top, Spacing.xl)
                    title
                        .typography(.title)
                        .padding(.top, Spacing.xl)
                        .accessibilityAddTraits(.isHeader)
                    message
                        .typography(.body)
                        .foregroundStyle(AppColor.textSecondary.color)
                        .padding(.top, Spacing.xs)
                    details.padding(.top, Spacing.l)
                }
                .padding(.bottom, Spacing.l)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button { Task { await primaryAction() } } label: {
                if viewModel.isRequesting {
                    ProgressView().tint(AppColor.onAccent.color)
                } else {
                    primaryTitle
                }
            }
            .buttonStyle(.primary)
            .disabled(viewModel.isRequesting)
            Button { Task { await viewModel.skip() } } label: { Text("permissions.notNow", bundle: .module) }
                .buttonStyle(.text(.accent))
                .disabled(viewModel.isRequesting)
                .padding(.bottom, Spacing.xxs)
        }
        .foregroundStyle(AppColor.textPrimary.color)
        .padding(.horizontal, Spacing.onboardingScreenMargin)
        .background(AppColor.background.color.ignoresSafeArea())
    }
}
