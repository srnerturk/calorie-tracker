import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 2 (design 02).
struct GoalScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        QuestionScreen(
            viewModel: viewModel, step: .goal,
            title: Text("onboarding.goal.title", bundle: .module),
            subtitle: Text("onboarding.goal.subtitle", bundle: .module)
        ) {
            VStack(spacing: Spacing.s) {
                ForEach(Goal.allCases, id: \.self) { goal in
                    let isSelected = viewModel.answers.goal == goal
                    SelectionCard(
                        title: goal.title, subtitle: goal.subtitle, isSelected: isSelected,
                        action: { viewModel.selectGoal(goal) },
                        leading: {
                            SelectionIconBox(background: isSelected ? .accent : goal.iconColors.background) {
                                Image(systemName: goal.systemImage)
                                    .font(.title2.weight(.semibold))
                                    .foregroundStyle((isSelected ? AppColor.onAccent : goal.iconColors.foreground)
                                        .color)
                            }
                        }
                    )
                }
            }
        }
    }
}
