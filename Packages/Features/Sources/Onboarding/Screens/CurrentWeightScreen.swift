import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 6 (design 03): 35–300 kg.
struct CurrentWeightScreen: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        let units = BodyUnits(viewModel.answers.unitSystem)
        let weightKg = viewModel.answers.currentWeightKg ?? BodyMeasurementLimits.weightKg.lowerBound
        QuestionScreen(
            viewModel: viewModel, step: .currentWeight,
            title: Text("onboarding.currentWeight.title", bundle: .module),
            subtitle: Text("onboarding.currentWeight.subtitle", bundle: .module)
        ) {
            WeightPicker(
                units: units,
                weightKg: weightKg,
                unitSystem: Binding(get: { viewModel.answers.unitSystem }, set: { viewModel.setUnitSystem($0) }),
                onChange: viewModel.setCurrentWeightKg,
                accessibilityLabel: Text("onboarding.currentWeight.accessibility", bundle: .module)
            )
        }
    }
}

/// Weight ruler in kg or lb, shared by the current and target weight screens.
struct WeightPicker: View {
    let units: BodyUnits
    let weightKg: Double
    let unitSystem: Binding<UnitSystem>
    let onChange: (Double) -> Void
    let accessibilityLabel: Text
    @Environment(\.locale) private var locale

    var body: some View {
        MeasurementPicker(
            unitSystem: unitSystem,
            unitLabel: { BodyUnits($0).weightUnit },
            value: Text(verbatim: units.weightNumber(weightKg, locale: locale)),
            unit: units.weightUnit,
            ruler: units.weightRuler,
            rulerValue: Binding(
                get: { units.displayWeight(weightKg) },
                set: { onChange(units.kilograms(fromDisplay: $0)) }
            ),
            rulerLabel: { $0.formatted(.number.precision(.fractionLength(0)).locale(locale)) },
            accessibilityLabel: accessibilityLabel
        )
    }
}
