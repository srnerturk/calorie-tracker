import Domain
import Testing

/// Analysis §6.4.
@Suite("MinimumCalorieFloor")
struct MinimumCalorieFloorTests {
    @Test("The floor is 1200 kcal for women and 1500 kcal for men", arguments: [(Sex.female, 1200), (.male, 1500)])
    func floorBySex(sex: Sex, expected: Int) {
        #expect(MinimumCalorieFloor.calories(for: sex) == expected)
    }
}
