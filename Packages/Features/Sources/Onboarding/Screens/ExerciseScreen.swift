import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 10 (design A06). Not used in the MVP calculation, so the design's note
/// about adding exercise calories is left out (decided 2026-12-11).
struct ExerciseScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        QuestionScreen(
            viewModel: viewModel, step: .exercise,
            title: Text("onboarding.exercise.title", bundle: .module),
            subtitle: Text("onboarding.exercise.subtitle", bundle: .module)
        ) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Spacing.s), GridItem(.flexible())], spacing: Spacing.s) {
                ForEach(ExerciseFrequency.allCases, id: \.self) { frequency in
                    tile(frequency, isSelected: viewModel.answers.exerciseFrequency == frequency)
                }
            }
        }
    }

    private func tile(_ frequency: ExerciseFrequency, isSelected: Bool) -> some View {
        Button { viewModel.selectExercise(frequency) } label: {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                SelectionIndicator(isSelected: isSelected)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                Spacer(minLength: 0)
                frequency.value
                    .typography(.numericL)
                    .foregroundStyle(AppColor.textPrimary.color)
                Text("onboarding.exercise.unit", bundle: .module)
                    .typography(.callout)
                    .foregroundStyle(AppColor.textSecondary.color)
            }
            .padding(Spacing.m)
            .frame(minHeight: Layout.numberTileHeight)
            .selectableCardBackground(isSelected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
