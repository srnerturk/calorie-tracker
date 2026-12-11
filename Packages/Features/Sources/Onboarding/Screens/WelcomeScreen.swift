import DesignSystem
import SwiftUI

/// Analysis §5.1 screen 1 (design Main). "I already have an account" waits for Sign in with Apple (Phase 2).
struct WelcomeScreen: View {
    let appName: String
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "leaf.fill")
                    .font(.body.weight(.bold))
                    .foregroundStyle(AppColor.onAccent.color)
                    .frame(width: Layout.minTouchTarget, height: Layout.minTouchTarget)
                    .background(AppColor.accent.color, in: RoundedRectangle(cornerRadius: Radius.small))
                    .accessibilityHidden(true)
                Text(verbatim: appName)
                    .typography(.title2)
                    .foregroundStyle(AppColor.textPrimary.color)
            }
            .padding(.top, Spacing.s)

            illustration
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.l)

            Text("onboarding.welcome.title", bundle: .module)
                .typography(.largeTitle)
                .foregroundStyle(AppColor.textPrimary.color)
                .accessibilityAddTraits(.isHeader)
            Text("onboarding.welcome.subtitle", bundle: .module)
                .typography(.body)
                .foregroundStyle(AppColor.textSecondary.color)
                .padding(.top, Spacing.s)

            Spacer(minLength: Spacing.xl)

            Button(action: onStart) { Text("onboarding.welcome.start", bundle: .module) }
                .buttonStyle(.primary)
                .padding(.bottom, Spacing.xs)
        }
        .padding(.horizontal, Spacing.xl)
        .background(AppColor.background.color.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    /// A plate with sample estimates floating around it; decorative.
    private var illustration: some View {
        ZStack {
            Circle()
                .fill(AppColor.accentSoft.color)
                .frame(width: Layout.welcomeHaloDiameter, height: Layout.welcomeHaloDiameter)
            Circle()
                .fill(AppColor.surface.color)
                .frame(width: Layout.welcomePlateDiameter, height: Layout.welcomePlateDiameter)
                .cardElevation(cornerRadius: Layout.welcomePlateDiameter / 2)
                .overlay {
                    Image(systemName: "fork.knife")
                        .font(.system(size: Layout.sheetIconBox, weight: .semibold))
                        .foregroundStyle(AppColor.carbs.color)
                }
            VStack(spacing: Spacing.xl) {
                estimateChip("onboarding.welcome.sample.first", color: .carbs)
                    .frame(maxWidth: .infinity, alignment: .leading)
                estimateChip("onboarding.welcome.sample.second", color: .fat)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                estimateChip("onboarding.welcome.sample.protein", color: .protein)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, Spacing.xl)
            }
        }
        .accessibilityHidden(true)
    }

    private func estimateChip(_ key: LocalizedStringKey, color: AppColor) -> some View {
        HStack(spacing: Spacing.xs) {
            Circle().fill(color.color).frame(width: Spacing.xs, height: Spacing.xs)
            Text(key, bundle: .module)
                .typography(.footnote)
                .foregroundStyle(AppColor.textPrimary.color)
        }
        .padding(.horizontal, Spacing.s)
        .padding(.vertical, Spacing.xs)
        .background(AppColor.surface.color, in: Capsule())
        .cardElevation(cornerRadius: Radius.button)
    }
}
