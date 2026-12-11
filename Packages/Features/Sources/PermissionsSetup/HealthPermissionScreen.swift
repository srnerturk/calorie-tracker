import DesignSystem
import SwiftUI

/// Analysis §5.1 screen 18, §15 (design A10, with the data list corrected to §15).
struct HealthPermissionScreen: View {
    let viewModel: PermissionsSetupViewModel

    var body: some View {
        PermissionScreen(
            viewModel: viewModel,
            title: Text("permissions.health.title", bundle: .module),
            message: Text("permissions.health.message", bundle: .module),
            primaryTitle: Text("permissions.health.connect", bundle: .module),
            primaryAction: viewModel.connectHealth,
            illustration: { illustration },
            details: { details }
        )
    }

    private var illustration: some View {
        HStack(spacing: Spacing.l) {
            appTile(systemImage: "leaf.fill", foreground: .onAccent, background: .accent)
            Image(systemName: "arrow.left.arrow.right").foregroundStyle(AppColor.textSecondary.color)
            appTile(systemImage: "heart.fill", foreground: .fat, background: .surface)
        }
        .accessibilityHidden(true)
    }

    private func appTile(systemImage: String, foreground: AppColor, background: AppColor) -> some View {
        Image(systemName: systemImage)
            .font(.largeTitle)
            .foregroundStyle(foreground.color)
            .frame(width: Layout.stepIllustration, height: Layout.stepIllustration)
            .background(background.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
            .cardElevation()
    }

    private var details: some View {
        VStack(spacing: Spacing.s) {
            VStack(alignment: .leading, spacing: Spacing.m) {
                dataRow(
                    icon: "arrow.down.circle.fill",
                    color: .protein,
                    background: .proteinSoft,
                    title: "permissions.health.read.title",
                    detail: "permissions.health.read.detail"
                )
                dataRow(
                    icon: "arrow.up.circle.fill",
                    color: .carbs,
                    background: .carbsSoft,
                    title: "permissions.health.write.title",
                    detail: "permissions.health.write.detail"
                )
            }
            .padding(Spacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
            .cardElevation()
            InfoCard(.info, systemImage: "info.circle", message: Text("permissions.health.note", bundle: .module))
        }
    }

    private func dataRow(
        icon: String, color: AppColor, background: AppColor, title: LocalizedStringKey, detail: LocalizedStringKey
    ) -> some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: icon)
                .foregroundStyle(color.color)
                .frame(width: Layout.minTouchTarget, height: Layout.minTouchTarget)
                .background(background.color, in: RoundedRectangle(cornerRadius: Radius.small, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title, bundle: .module).typography(.body, weight: .bold)
                Text(detail, bundle: .module).typography(.subheadline).foregroundStyle(AppColor.textSecondary.color)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
