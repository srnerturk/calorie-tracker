import Domain
import Foundation
import SwiftUI

/// Locale-aware text for weights, heights and energy. Never concatenate numbers and units by hand.
extension BodyUnits {
    /// "82" or "82,4" (kg); whole pounds.
    func weightNumber(_ kilograms: Double, locale: Locale) -> String {
        let fraction = system == .metric ? 0 ... 1 : 0 ... 0
        return displayWeight(kilograms).formatted(.number.precision(.fractionLength(fraction)).locale(locale))
    }

    /// "82 kg" / "181 lb".
    func weightWithUnit(_ kilograms: Double, locale: Locale) -> String {
        let measurement = system == .metric
            ? Measurement(value: kilograms, unit: UnitMass.kilograms)
            : Measurement(value: displayWeight(kilograms), unit: UnitMass.pounds)
        let fraction = system == .metric ? 0 ... 1 : 0 ... 0
        return measurement.formatted(.measurement(
            width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(fraction))
        ).locale(locale))
    }

    var weightUnit: Text {
        system == .metric ? Text("onboarding.unit.kg", bundle: .module) : Text("onboarding.unit.lb", bundle: .module)
    }

    /// "178 cm" or "5′ 10″".
    func heightWithUnit(_ centimetres: Double, locale: Locale) -> String {
        switch system {
        case .metric:
            Measurement(value: centimetres, unit: UnitLength.centimeters).formatted(.measurement(
                width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0))
            ).locale(locale))
        case .imperial:
            Self.feetAndInchesText(fromInches: displayHeight(centimetres), locale: locale)
        }
    }

    /// Ruler label: "170" (cm) or "5′" (whole feet).
    func heightRulerLabel(_ displayValue: Double, locale: Locale) -> String {
        switch system {
        case .metric:
            displayValue.formatted(.number.precision(.fractionLength(0)).locale(locale))
        case .imperial:
            Measurement(value: (displayValue / Double(Self.inchesPerFoot)).rounded(.down), unit: UnitLength.feet)
                .formatted(.measurement(width: .narrow, usage: .asProvided).locale(locale))
        }
    }

    static func feetAndInchesText(fromInches inches: Double, locale: Locale) -> String {
        let parts = feetAndInches(fromInches: inches)
        let feet = Measurement(value: Double(parts.feet), unit: UnitLength.feet)
        let rest = Measurement(value: Double(parts.inches), unit: UnitLength.inches)
        let style = Measurement<UnitLength>.FormatStyle(width: .narrow, usage: .asProvided).locale(locale)
        return "\(feet.formatted(style)) \(rest.formatted(style))"
    }
}

/// "1.850", "2,75 L", "%30", dates.
enum PlanText {
    static func calories(_ value: Int, locale: Locale) -> String {
        value.formatted(.number.locale(locale))
    }

    static func liters(fromMilliliters milliliters: Int, locale: Locale) -> String {
        Measurement(value: Double(milliliters), unit: UnitVolume.milliliters).converted(to: .liters)
            .formatted(.measurement(
                width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0 ... 2))
            ).locale(locale))
    }

    static func percent(_ fraction: Double, locale: Locale) -> String {
        fraction.formatted(.percent.precision(.fractionLength(0)).locale(locale))
    }

    static func date(_ date: Date, locale: Locale) -> String {
        date.formatted(.dateTime.day().month(.wide).year().locale(locale))
    }

    static func bodyMassIndex(_ value: Double, locale: Locale) -> String {
        value.formatted(.number.precision(.fractionLength(1)).locale(locale))
    }

    static func pace(_ kilogramsPerWeek: Double, units: BodyUnits, locale: Locale) -> String {
        units.displayWeight(kilogramsPerWeek).formatted(.number.precision(.fractionLength(1 ... 2)).locale(locale))
    }
}
