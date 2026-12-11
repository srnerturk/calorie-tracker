import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 7 (design A04): target weight with feedback. The BMI check runs on "Continue".
struct TargetWeightScreen: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        let units = BodyUnits(viewModel.answers.unitSystem)
        let currentKg = viewModel.answers.currentWeightKg ?? BodyMeasurementLimits.weightKg.lowerBound
        let targetKg = viewModel.answers.targetWeightKg ?? currentKg
        QuestionScreen(
            viewModel: viewModel, step: .targetWeight,
            title: Text("onboarding.targetWeight.title", bundle: .module),
            subtitle: Text(
                "onboarding.targetWeight.subtitle \(units.weightWithUnit(currentKg, locale: locale))", bundle: .module
            )
        ) {
            VStack(spacing: Spacing.l) {
                WeightPicker(
                    units: units,
                    weightKg: targetKg,
                    unitSystem: Binding(get: { viewModel.answers.unitSystem }, set: { viewModel.setUnitSystem($0) }),
                    onChange: viewModel.setTargetWeightKg,
                    accessibilityLabel: Text("onboarding.targetWeight.accessibility", bundle: .module)
                )
                if let feedback = viewModel.targetWeightFeedback {
                    feedbackCard(feedback, units: units)
                }
            }
        }
    }

    @ViewBuilder
    private func feedbackCard(_ feedback: TargetWeightFeedback, units: BodyUnits) -> some View {
        let difference = units.weightWithUnit(feedback.differenceKg, locale: locale)
        let bmi = PlanText.bodyMassIndex(feedback.bodyMassIndex, locale: locale)
        if feedback.isAgainstGoal {
            InfoCard(
                .warning, systemImage: "exclamationmark.circle",
                message: viewModel.answers.goal == .gain
                    ? Text("onboarding.targetWeight.againstGoal.gain", bundle: .module)
                    : Text("onboarding.targetWeight.againstGoal.lose", bundle: .module)
            )
        } else {
            InfoCard(
                .positive, systemImage: "target",
                title: viewModel.answers.goal == .gain
                    ? Text("onboarding.targetWeight.feedback.gain \(difference)", bundle: .module)
                    : Text("onboarding.targetWeight.feedback.lose \(difference)", bundle: .module),
                message: feedback.isInHealthyRange
                    ? Text("onboarding.targetWeight.bmi.healthy \(bmi)", bundle: .module)
                    : Text("onboarding.targetWeight.bmi \(bmi)", bundle: .module)
            )
        }
    }
}
