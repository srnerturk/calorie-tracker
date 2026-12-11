@testable import DesignSystem
import Testing

/// The ruler's ticks: one per `step` across `range`, with labels every `majorEvery` ticks.
@Suite("RulerScale")
struct RulerScaleTests {
    private let weight = RulerScale(range: 35 ... 300, step: 0.1, majorEvery: 10)

    @Test("One tick per step, both ends included")
    func tickCount() {
        #expect(weight.tickCount == 2651)
        #expect(RulerScale(range: 120 ... 230, step: 1, majorEvery: 10).tickCount == 111)
    }

    @Test("A value maps to the nearest tick and back")
    func roundTrip() {
        #expect(weight.index(for: 82) == 470)
        #expect(weight.value(at: 470) == 82)
        #expect(weight.index(for: 82.04) == 470)
    }

    @Test("Values outside the range snap to the ends")
    func clamps() {
        #expect(weight.index(for: 10) == 0)
        #expect(weight.index(for: 500) == 2650)
    }

    @Test("Tick values do not drift with floating-point steps")
    func noDrift() {
        #expect(weight.value(at: 2650) == 300)
        #expect(weight.value(at: 1) == 35.1)
    }

    @Test("Major ticks fall every `majorEvery` ticks from the start, half ticks in between")
    func tickKinds() {
        #expect(weight.kind(at: 0) == .major)
        #expect(weight.kind(at: 5) == .half)
        #expect(weight.kind(at: 7) == .minor)
        #expect(weight.kind(at: 10) == .major)
    }
}
