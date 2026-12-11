import Domain
@testable import Onboarding
import Testing

/// Storage is metric; imperial is display only.
@Suite("BodyUnits")
struct BodyUnitsTests {
    @Test("Weight shows in kilograms or pounds and converts back")
    func weightConversion() {
        #expect(BodyUnits(.metric).displayWeight(82) == 82)
        #expect(abs(BodyUnits(.imperial).displayWeight(82) - 180.78) < 0.01)
        #expect(abs(BodyUnits(.imperial).kilograms(fromDisplay: 180.78) - 82) < 0.01)
    }

    @Test("Height shows in centimetres or inches and converts back")
    func heightConversion() {
        #expect(BodyUnits(.metric).displayHeight(178) == 178)
        #expect(abs(BodyUnits(.imperial).displayHeight(177.8) - 70) < 0.000_1)
        #expect(abs(BodyUnits(.imperial).centimetres(fromDisplay: 70) - 177.8) < 0.000_1)
    }

    @Test("Ruler ranges stay inside the accepted limits in either unit")
    func rulerRanges() {
        #expect(BodyUnits(.metric).weightRuler.range == BodyMeasurementLimits.weightKg)
        #expect(BodyUnits(.imperial).weightRuler.range == 78 ... 661)
        #expect(BodyUnits(.metric).heightRuler.range == BodyMeasurementLimits.heightCm)
        #expect(BodyUnits(.imperial).heightRuler.range == 48 ... 90)
    }

    @Test("Feet and inches split a height in whole inches")
    func feetAndInches() {
        #expect(BodyUnits.feetAndInches(fromInches: 70) == (feet: 5, inches: 10))
        #expect(BodyUnits.feetAndInches(fromInches: 72) == (feet: 6, inches: 0))
    }
}
