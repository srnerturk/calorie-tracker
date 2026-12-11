import DesignSystem
import SwiftUI

/// Analysis §5.3 (design A13): the flow stops for under-18s. iOS apps cannot quit themselves, so the
/// design's "Exit the app" button is left out (decided 2026-12-11).
struct UnderageScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                CircleIconButton(
                    systemImage: "chevron.left",
                    accessibilityLabel: Text("onboarding.back", bundle: .module),
                    action: viewModel.correctBirthDate
                )
                Spacer()
            }
            .padding(.top, Spacing.xxs)
            ScrollView {
                VStack(spacing: 0) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.largeTitle)
                        .foregroundStyle(AppColor.water.color)
                        .frame(width: Layout.heroIconBox, height: Layout.heroIconBox)
                        .background(AppColor.waterSoft.color, in: RoundedRectangle(cornerRadius: Radius.sheet))
                        .accessibilityHidden(true)
                        .padding(.top, Spacing.xl)
                    Text("onboarding.underage.title", bundle: .module)
                        .typography(.title)
                        .multilineTextAlignment(.center)
                        .padding(.top, Spacing.xl)
                        .accessibilityAddTraits(.isHeader)
                    Text("onboarding.underage.message", bundle: .module)
                        .typography(.body)
                        .foregroundStyle(AppColor.textSecondary.color)
                        .multilineTextAlignment(.center)
                        .padding(.top, Spacing.s)
                    advice.padding(.top, Spacing.xl)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            Button(action: viewModel.correctBirthDate) {
                Text("onboarding.underage.correctBirthDate", bundle: .module)
            }
            .buttonStyle(.secondary)
            .padding(.bottom, Spacing.xs)
        }
        .foregroundStyle(AppColor.textPrimary.color)
        .padding(.horizontal, Spacing.onboardingScreenMargin)
        .background(AppColor.background.color.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var advice: some View {
        HStack(alignment: .top, spacing: Spacing.s) {
            Image(systemName: "heart.fill")
                .foregroundStyle(AppColor.accent.color)
                .frame(width: Layout.minTouchTarget, height: Layout.minTouchTarget)
                .background(AppColor.accentSoft.color, in: RoundedRectangle(cornerRadius: Radius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("onboarding.underage.advice.title", bundle: .module).typography(.headline)
                Text("onboarding.underage.advice.message", bundle: .module)
                    .typography(.subheadline)
                    .foregroundStyle(AppColor.textSecondary.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.m)
        .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .cardElevation()
        .accessibilityElement(children: .combine)
    }
}
