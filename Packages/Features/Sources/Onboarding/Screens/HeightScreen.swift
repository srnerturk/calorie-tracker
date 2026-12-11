import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 5 (design A03): 120–230 cm.
struct HeightScreen: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        let units = BodyUnits(viewModel.answers.unitSystem)
        let heightCm = viewModel.answers.heightCm ?? BodyMeasurementLimits.heightCm.lowerBound
        QuestionScreen(
            viewModel: viewModel, step: .height,
            title: Text("onboarding.height.title", bundle: .module),
            subtitle: Text("onboarding.height.subtitle", bundle: .module)
        ) {
            MeasurementPicker(
                unitSystem: Binding(get: { viewModel.answers.unitSystem }, set: { viewModel.setUnitSystem($0) }),
                unitLabel: { $0 == .metric
                    ? Text("onboarding.unit.cm", bundle: .module)
                    : Text("onboarding.unit.ftIn", bundle: .module)
                },
                value: units.system == .metric
                    ?
                    Text(units.displayHeight(heightCm)
                        .formatted(.number.precision(.fractionLength(0)).locale(locale)))
                    : Text(verbatim: BodyUnits.feetAndInchesText(
                        fromInches: units.displayHeight(heightCm),
                        locale: locale
                    )),
                unit: units.system == .metric ? Text("onboarding.unit.cm", bundle: .module) : nil,
                ruler: units.heightRuler,
                rulerValue: Binding(
                    get: { units.displayHeight(heightCm) },
                    set: { viewModel.setHeightCm(units.centimetres(fromDisplay: $0)) }
                ),
                rulerLabel: { units.heightRulerLabel($0, locale: locale) },
                accessibilityLabel: Text("onboarding.height.accessibility", bundle: .module)
            )
        }
    }
}
