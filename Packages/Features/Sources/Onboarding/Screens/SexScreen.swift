import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 3 (design A01). Only the two options the BMR formula needs (decided 2026-12-11).
struct SexScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        QuestionScreen(
            viewModel: viewModel, step: .sex,
            title: Text("onboarding.sex.title", bundle: .module),
            subtitle: Text("onboarding.sex.subtitle", bundle: .module)
        ) {
            VStack(spacing: Spacing.s) {
                ForEach(Sex.allCases, id: \.self) { sex in
                    let isSelected = viewModel.answers.sex == sex
                    SelectionCard(
                        title: sex.title, isSelected: isSelected,
                        action: { viewModel.selectSex(sex) },
                        leading: {
                            SelectionIconBox(background: isSelected ? .surface : sex.iconBackground) {
                                Image(systemName: "person.fill")
                                    .font(.title2)
                                    .foregroundStyle(AppColor.textPrimary.color)
                            }
                        }
                    )
                }
            }
        }
    }
}
