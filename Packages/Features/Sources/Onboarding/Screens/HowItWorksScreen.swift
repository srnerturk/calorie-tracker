import DesignSystem
import SwiftUI

/// Analysis §5.1 screen 13 (design A09).
struct HowItWorksScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        QuestionScreen(
            viewModel: viewModel, step: .howItWorks,
            title: Text("onboarding.howItWorks.title", bundle: .module),
            subtitle: Text("onboarding.howItWorks.subtitle", bundle: .module),
            continueTitle: Text("onboarding.howItWorks.continue", bundle: .module)
        ) {
            VStack(spacing: Spacing.s) {
                row(
                    number: 1,
                    systemImage: "camera.fill",
                    title: "onboarding.howItWorks.photo.title",
                    message: "onboarding.howItWorks.photo.message"
                )
                row(
                    number: 2,
                    systemImage: "checklist",
                    title: "onboarding.howItWorks.review.title",
                    message: "onboarding.howItWorks.review.message"
                )
                row(
                    number: 3,
                    systemImage: "chart.pie.fill",
                    title: "onboarding.howItWorks.track.title",
                    message: "onboarding.howItWorks.track.message"
                )
                InfoCard(
                    .info,
                    systemImage: "info.circle",
                    message: Text("onboarding.howItWorks.note", bundle: .module)
                )
                .padding(.top, Spacing.xxs)
            }
        }
    }

    private func row(
        number: Int,
        systemImage: String,
        title: LocalizedStringKey,
        message: LocalizedStringKey
    ) -> some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: systemImage)
                .font(.title)
                .foregroundStyle(AppColor.accent.color)
                .frame(width: Layout.stepIllustration, height: Layout.stepIllustration)
                .background(
                    AppColor.accentSoft.color,
                    in: RoundedRectangle(cornerRadius: Radius.smallCard, style: .continuous)
                )
                .overlay(alignment: .topLeading) {
                    Text(number, format: .number)
                        .typography(.footnote, weight: .heavy)
                        .foregroundStyle(AppColor.background.color)
                        .frame(width: Layout.stepNumberBadge, height: Layout.stepNumberBadge)
                        .background(AppColor.textPrimary.color, in: Circle())
                        .offset(x: -Spacing.xxs, y: -Spacing.xxs)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title, bundle: .module).typography(.headline)
                Text(message, bundle: .module)
                    .typography(.subheadline)
                    .foregroundStyle(AppColor.textSecondary.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(AppColor.textPrimary.color)
        .padding(Spacing.m)
        .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .cardElevation()
        .accessibilityElement(children: .combine)
    }
}
