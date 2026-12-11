import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 9, §5.2 (design A05). Labels follow the analysis's multiplier table.
struct ActivityScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        QuestionScreen(
            viewModel: viewModel, step: .activity,
            title: Text("onboarding.activity.title", bundle: .module),
            subtitle: Text("onboarding.activity.subtitle", bundle: .module)
        ) {
            VStack(spacing: Spacing.xs) {
                ForEach(ActivityLevel.allCases, id: \.self) { level in
                    let isSelected = viewModel.answers.activityLevel == level
                    SelectionCard(
                        title: level.title, subtitle: level.subtitle, isSelected: isSelected,
                        action: { viewModel.selectActivity(level) },
                        leading: {
                            Image(systemName: "cellularbars", variableValue: level.intensity)
                                .font(.title2)
                                .foregroundStyle((isSelected ? AppColor.accent : AppColor.textSecondary).color)
                                .frame(width: Layout.minTouchTarget)
                                .accessibilityHidden(true)
                        }
                    )
                }
            }
        }
    }
}
