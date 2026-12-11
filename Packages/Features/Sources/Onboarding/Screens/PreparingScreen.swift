import DesignSystem
import SwiftUI

/// Analysis §5.1 screen 16 (design 05): a short animation while the plan is "prepared".
struct PreparingScreen: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    private static let stepTitles: [LocalizedStringKey] = [
        "onboarding.preparing.metabolism",
        "onboarding.preparing.calories",
        "onboarding.preparing.macros",
        "onboarding.preparing.water",
    ]

    var body: some View {
        let fraction = Double(viewModel.preparedStepCount) / Double(OnboardingViewModel.preparationStepCount)
        VStack(spacing: 0) {
            Spacer(minLength: Spacing.xl)
            RingProgress(fraction: fraction, color: .accent, lineWidth: Layout.preparingRingLineWidth)
                .frame(width: Layout.preparingRingDiameter, height: Layout.preparingRingDiameter)
                .overlay {
                    Text(verbatim: PlanText.percent(fraction, locale: locale))
                        .typography(.numericL)
                        .contentTransition(.numericText())
                }
                .animation(.easeInOut, value: fraction)
            Text("onboarding.preparing.title", bundle: .module)
                .typography(.title)
                .multilineTextAlignment(.center)
                .padding(.top, Spacing.xl)
                .accessibilityAddTraits(.isHeader)
            Text("onboarding.preparing.subtitle", bundle: .module)
                .typography(.body)
                .foregroundStyle(AppColor.textSecondary.color)
                .multilineTextAlignment(.center)
                .padding(.top, Spacing.xs)
            VStack(spacing: Spacing.xxs) {
                ForEach(Self.stepTitles.indices, id: \.self) { index in
                    stepRow(Self.stepTitles[index], index: index)
                }
            }
            .padding(.vertical, Spacing.xs)
            .padding(.horizontal, Spacing.m)
            .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
            .cardElevation()
            .padding(.top, Spacing.xl)
            Spacer(minLength: Spacing.xl)
        }
        .foregroundStyle(AppColor.textPrimary.color)
        .padding(.horizontal, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background.color.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task { await viewModel.runPreparation() }
    }

    private func stepRow(_ title: LocalizedStringKey, index: Int) -> some View {
        let isDone = index < viewModel.preparedStepCount
        let isCurrent = index == viewModel.preparedStepCount
        return HStack(spacing: Spacing.m) {
            ZStack {
                if isDone {
                    SelectionIndicator(isSelected: true)
                } else if isCurrent {
                    ProgressView().tint(AppColor.accent.color)
                } else {
                    SelectionIndicator(isSelected: false)
                }
            }
            .frame(width: Layout.selectionIndicator, height: Layout.selectionIndicator)
            Text(title, bundle: .module)
                .typography(.body, weight: isDone || isCurrent ? .semibold : .regular)
                .foregroundStyle((isDone || isCurrent ? AppColor.textPrimary : AppColor.textSecondary).color)
            Spacer()
        }
        .frame(minHeight: Layout.minTouchTarget)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isDone ? .isSelected : [])
    }
}
