import Domain
import Testing

/// Analysis §5.1, screens 5–7.
@Suite("BodyMeasurementLimits")
struct BodyMeasurementLimitsTests {
    @Test("Height is accepted from 120 to 230 cm")
    func heightRange() {
        #expect(BodyMeasurementLimits.heightCm == 120 ... 230)
    }

    @Test("Weight is accepted from 35 to 300 kg")
    func weightRange() {
        #expect(BodyMeasurementLimits.weightKg == 35 ... 300)
    }
}
