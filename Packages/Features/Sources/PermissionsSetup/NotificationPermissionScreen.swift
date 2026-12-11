import DesignSystem
import SwiftUI

/// Analysis §5.1 screen 17, §10 (design A11). During a trial it leads with the reminder before charging.
struct NotificationPermissionScreen: View {
    let viewModel: PermissionsSetupViewModel

    var body: some View {
        PermissionScreen(
            viewModel: viewModel,
            title: Text("permissions.notifications.title", bundle: .module),
            message: viewModel.mentionsTrialReminder
                ? Text("permissions.notifications.message.trial", bundle: .module)
                : Text("permissions.notifications.message", bundle: .module),
            primaryTitle: Text("permissions.notifications.allow", bundle: .module),
            primaryAction: viewModel.allowNotifications,
            illustration: { samples },
            details: { EmptyView() }
        )
    }

    private var samples: some View {
        VStack(spacing: Spacing.xs) {
            if viewModel.mentionsTrialReminder {
                sample("permissions.notifications.sample.trial.title", "permissions.notifications.sample.trial.body")
            }
            sample("permissions.notifications.sample.meal.title", "permissions.notifications.sample.meal.body")
            sample("permissions.notifications.sample.water.title", "permissions.notifications.sample.water.body")
        }
        .padding(Spacing.m)
        .background(AppColor.accentSoft.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .accessibilityHidden(true)
    }

    private func sample(_ title: LocalizedStringKey, _ body: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: Spacing.s) {
            Image(systemName: "leaf.fill")
                .font(.footnote.weight(.bold))
                .foregroundStyle(AppColor.onAccent.color)
                .frame(width: Layout.selectionIndicator + Spacing.xs, height: Layout.selectionIndicator + Spacing.xs)
                .background(AppColor.accent.color, in: RoundedRectangle(cornerRadius: Radius.badge))
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title, bundle: .module).typography(.subheadline, weight: .bold)
                Text(body, bundle: .module)
                    .typography(.subheadline)
                    .foregroundStyle(AppColor.textSecondary.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.s)
        .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.smallCard, style: .continuous))
        .cardElevation(cornerRadius: Radius.smallCard)
    }
}
