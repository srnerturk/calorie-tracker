import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 11 (design A07): the analysis's four options. Context for food recognition only.
struct DietScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        QuestionScreen(
            viewModel: viewModel, step: .diet,
            title: Text("onboarding.diet.title", bundle: .module),
            subtitle: Text("onboarding.diet.subtitle", bundle: .module)
        ) {
            VStack(spacing: Spacing.s) {
                ForEach(DietPreference.allCases, id: \.self) { preference in
                    let isSelected = viewModel.answers.dietPreference == preference
                    SelectionCard(
                        title: preference.title, subtitle: preference.subtitle, isSelected: isSelected,
                        action: { viewModel.selectDiet(preference) },
                        leading: {
                            SelectionIconBox(background: isSelected ? .surface : .fill) {
                                Image(systemName: preference.systemImage)
                                    .font(.title3)
                                    .foregroundStyle(AppColor.accent.color)
                            }
                        }
                    )
                }
            }
        }
    }
}
