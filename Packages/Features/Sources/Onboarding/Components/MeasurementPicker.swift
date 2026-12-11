import DesignSystem
import Domain
import SwiftUI

/// Unit switch, the large current value and the ruler underneath (design A03, 03, A04).
struct MeasurementPicker: View {
    @Binding var unitSystem: UnitSystem
    let unitLabel: (UnitSystem) -> Text
    let value: Text
    let unit: Text?
    let ruler: BodyUnits.Ruler
    let rulerValue: Binding<Double>
    let rulerLabel: (Double) -> String
    let accessibilityLabel: Text

    var body: some View {
        VStack(spacing: 0) {
            SegmentedPicker(
                options: UnitSystem.allCases,
                selection: $unitSystem,
                label: unitLabel
            )
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                value
                    .typography(.numericXL)
                    .foregroundStyle(AppColor.textPrimary.color)
                    .contentTransition(.numericText())
                unit?
                    .typography(.title2)
                    .foregroundStyle(AppColor.textSecondary.color)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.top, Spacing.xl)
            .accessibilityHidden(true)

            RulerPicker(
                value: rulerValue,
                in: ruler.range,
                step: ruler.step,
                majorEvery: ruler.majorEvery,
                accessibilityLabel: accessibilityLabel,
                label: rulerLabel
            )
            .padding(.horizontal, -Spacing.onboardingScreenMargin)
            .padding(.top, Spacing.xl)
            .id(unitSystem)

            Text("onboarding.ruler.hint", bundle: .module)
                .typography(.footnote, weight: .regular)
                .foregroundStyle(AppColor.textSecondary.color)
                .padding(.top, Spacing.xs)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }
}
