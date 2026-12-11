import Domain

/// Converts stored metric measurements to the unit system the user picked, and back.
struct BodyUnits {
    struct Ruler: Equatable {
        let range: ClosedRange<Double>
        let step: Double
        let majorEvery: Int
    }

    static let poundsPerKilogram = 2.204_622_62
    static let centimetresPerInch = 2.54
    static let inchesPerFoot = 12

    let system: UnitSystem

    init(_ system: UnitSystem) {
        self.system = system
    }

    func displayWeight(_ kilograms: Double) -> Double {
        system == .metric ? kilograms : kilograms * Self.poundsPerKilogram
    }

    func kilograms(fromDisplay value: Double) -> Double {
        system == .metric ? value : value / Self.poundsPerKilogram
    }

    func displayHeight(_ centimetres: Double) -> Double {
        system == .metric ? centimetres : centimetres / Self.centimetresPerInch
    }

    func centimetres(fromDisplay value: Double) -> Double {
        system == .metric ? value : value * Self.centimetresPerInch
    }

    /// 0.1 kg steps labelled every kilogram, or 1 lb steps labelled every 10 lb.
    var weightRuler: Ruler {
        switch system {
        case .metric: Ruler(range: BodyMeasurementLimits.weightKg, step: 0.1, majorEvery: 10)
        case .imperial: Ruler(range: inward(BodyMeasurementLimits.weightKg, by: displayWeight), step: 1, majorEvery: 10)
        }
    }

    /// 1 cm steps labelled every 10 cm, or 1 in steps labelled every foot.
    var heightRuler: Ruler {
        switch system {
        case .metric: Ruler(range: BodyMeasurementLimits.heightCm, step: 1, majorEvery: 10)
        case .imperial: Ruler(
                range: inward(BodyMeasurementLimits.heightCm, by: displayHeight), step: 1,
                majorEvery: Self.inchesPerFoot
            )
        }
    }

    static func feetAndInches(fromInches inches: Double) -> (feet: Int, inches: Int) {
        let total = Int(inches.rounded())
        return (total / inchesPerFoot, total % inchesPerFoot)
    }

    /// Converts a metric range and rounds it inward to whole display units, so every value stays accepted.
    private func inward(_ range: ClosedRange<Double>, by convert: (Double) -> Double) -> ClosedRange<Double> {
        convert(range.lowerBound).rounded(.up) ... convert(range.upperBound).rounded(.down)
    }
}
