import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.3 (design A14): the target's BMI is under 18.5; offer the lowest healthy target.
struct UnhealthyTargetSheet: View {
    @Bindable var viewModel: OnboardingViewModel
    let suggestedMinimumKg: Int
    @Environment(\.locale) private var locale

    var body: some View {
        let units = BodyUnits(viewModel.answers.unitSystem)
        let target = viewModel.answers.targetWeightKg ?? 0
        let height = units.heightWithUnit(viewModel.answers.heightCm ?? 0, locale: locale)
        let targetText = units.weightWithUnit(target, locale: locale)
        let bmi = PlanText.bodyMassIndex(viewModel.bodyMassIndex(forWeightKg: target) ?? 0, locale: locale)
        let range = healthyRangeText(units)
        let suggested = units.weightWithUnit(Double(suggestedMinimumKg), locale: locale)
        SafetySheetLayout(
            title: Text("onboarding.unhealthyTarget.title", bundle: .module),
            message: Text("onboarding.unhealthyTarget.message \(height) \(targetText) \(bmi) \(range)", bundle: .module)
        ) {
            Button { Task { await viewModel.acceptSuggestedTarget(suggestedMinimumKg) } } label: {
                Text("onboarding.unhealthyTarget.accept \(suggested)", bundle: .module)
            }
            .buttonStyle(.primary)
            Button(action: viewModel.dismissSheet) {
                Text("onboarding.unhealthyTarget.change", bundle: .module)
            }
            .buttonStyle(.text())
        }
    }

    private func healthyRangeText(_ units: BodyUnits) -> String {
        guard let range = viewModel.healthyWeightRangeKg else { return "" }
        let lower = units.weightNumber(Double(range.lowerBound), locale: locale)
        return "\(lower)–\(units.weightWithUnit(Double(range.upperBound), locale: locale))"
    }
}

/// Analysis §5.3: current BMI under 18.5 and the goal is to lose weight; offer maintain or gain.
struct LosingWeightNotAdvisedSheet: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        let units = BodyUnits(viewModel.answers.unitSystem)
        let current = viewModel.answers.currentWeightKg ?? 0
        let height = units.heightWithUnit(viewModel.answers.heightCm ?? 0, locale: locale)
        let weight = units.weightWithUnit(current, locale: locale)
        let bmi = PlanText.bodyMassIndex(viewModel.bodyMassIndex(forWeightKg: current) ?? 0, locale: locale)
        SafetySheetLayout(
            title: Text("onboarding.losingNotAdvised.title", bundle: .module),
            message: Text("onboarding.losingNotAdvised.message \(height) \(weight) \(bmi)", bundle: .module)
        ) {
            Button { Task { await viewModel.chooseGoalInstead(.maintain) } } label: { Goal.maintain.title }
                .buttonStyle(.primary)
            Button { Task { await viewModel.chooseGoalInstead(.gain) } } label: { Goal.gain.title }
                .buttonStyle(.text())
        }
    }
}

/// Warning icon, title, message and actions, in a bottom sheet.
private struct SafetySheetLayout<Actions: View>: View {
    let title: Text
    let message: Text
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Spacing.s) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.title)
                        .foregroundStyle(AppColor.over.color)
                        .frame(width: Layout.sheetIconBox, height: Layout.sheetIconBox)
                        .background(AppColor.overSoft.color, in: RoundedRectangle(cornerRadius: Radius.card))
                        .accessibilityHidden(true)
                    title
                        .typography(.title2)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    message
                        .typography(.callout, weight: .regular)
                        .foregroundStyle(AppColor.textSecondary.color)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: Spacing.xxs) { actions }
                .padding(.bottom, Spacing.xs)
        }
        .foregroundStyle(AppColor.textPrimary.color)
        .padding(.horizontal, Spacing.onboardingScreenMargin)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Radius.sheet)
        .presentationBackground(AppColor.surface.color)
    }
}
