import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 4 (design A02). The 18+ check runs on "Continue" (§5.3).
struct BirthDateScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        QuestionScreen(
            viewModel: viewModel, step: .birthDate,
            title: Text("onboarding.birthDate.title", bundle: .module),
            subtitle: Text("onboarding.birthDate.subtitle", bundle: .module)
        ) {
            VStack(spacing: Spacing.l) {
                DatePicker(
                    selection: Binding(
                        get: { viewModel.answers.birthDate ?? .now },
                        set: viewModel.setBirthDate
                    ),
                    in: ...Date.now,
                    displayedComponents: .date
                ) {
                    Text("onboarding.birthDate.picker", bundle: .module)
                }
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)

                if let age = viewModel.ageYears {
                    Badge(Text("onboarding.birthDate.age \(age)", bundle: .module))
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}
