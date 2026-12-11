import Domain
import Testing

@Suite("BodyMassIndex")
struct BodyMassIndexTests {
    @Test("BMI is kg divided by height in metres squared")
    func value() {
        #expect(BodyMassIndex.value(weightKg: 74, heightCm: 200) == 18.5)
    }

    @Test("The healthy weight range spans BMI 18.5 to 24.9 in whole kilograms inside it")
    func healthyRange() {
        // 178 cm: 58.6 … 78.9 kg (design A14 shows 59–78)
        #expect(BodyMassIndex.healthyWeightRangeKg(heightCm: 178) == 59 ... 78)
    }
}
