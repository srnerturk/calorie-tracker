import DesignSystem
import Domain
import SwiftUI

/// Layout shared by onboarding screens: header, title, optional subtitle, scrolling content and a
/// bottom action. Fills the screen's starting value when it appears.
struct QuestionScreen<Content: View, Action: View>: View {
    @Bindable var viewModel: OnboardingViewModel
    let step: OnboardingStep
    let title: Text
    var subtitle: Text?
    @ViewBuilder let content: Content
    @ViewBuilder let action: Action

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            OnboardingHeader(progress: viewModel.progress(at: step), onBack: viewModel.goBack)
                .padding(.top, Spacing.xxs)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    title
                        .typography(.title)
                        .foregroundStyle(AppColor.textPrimary.color)
                        .padding(.top, Spacing.xl)
                        .accessibilityAddTraits(.isHeader)
                    subtitle?
                        .typography(.body)
                        .foregroundStyle(AppColor.textSecondary.color)
                        .padding(.top, Spacing.xs)
                    content
                        .padding(.top, Spacing.xl)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            action
                .padding(.bottom, Spacing.xs)
        }
        .padding(.horizontal, Spacing.onboardingScreenMargin)
        .background(AppColor.background.color.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { viewModel.prepare(step) }
    }
}

extension QuestionScreen where Action == ContinueButton {
    /// A question whose bottom action is "Continue".
    init(
        viewModel: OnboardingViewModel,
        step: OnboardingStep,
        title: Text,
        subtitle: Text? = nil,
        continueTitle: Text = Text("onboarding.continue", bundle: .module),
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            viewModel: viewModel, step: step, title: title, subtitle: subtitle, content: content,
            action: { ContinueButton(viewModel: viewModel, step: step, title: continueTitle) }
        )
    }
}

/// "Continue": enabled once the step is answered.
struct ContinueButton: View {
    let viewModel: OnboardingViewModel
    let step: OnboardingStep
    let title: Text

    var body: some View {
        Button { Task { await viewModel.confirm(step) } } label: { title }
            .buttonStyle(.primary)
            .disabled(!viewModel.canContinue(from: step))
    }
}
