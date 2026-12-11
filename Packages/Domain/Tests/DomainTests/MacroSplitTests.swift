import Domain
import Testing

/// Analysis §6.5.
@Suite("MacroSplit")
struct MacroSplitTests {
    @Test("Losing weight splits 30/40/30 and rounds grams to 5")
    func losingWeightSplit() {
        // 555/4 = 138.75 → 140 · 740/4 = 185 · 555/9 = 61.7 → 60
        #expect(MacroSplit.grams(forCalories: 1850, goal: .lose) == MacroTargets(proteinG: 140, carbsG: 185, fatG: 60))
    }

    @Test("Maintaining and gaining split 25/50/25", arguments: [Goal.maintain, .gain])
    func maintainAndGainSplit(goal: Goal) {
        // 500/4 = 125 · 1000/4 = 250 · 500/9 = 55.6 → 55
        #expect(MacroSplit.grams(forCalories: 2000, goal: goal) == MacroTargets(proteinG: 125, carbsG: 250, fatG: 55))
    }

    @Test("A gram value exactly halfway between multiples of 5 rounds up")
    func halfwayRoundsUp() {
        // fat: 0.3 · 1875 / 9 = 62.5 → 65
        #expect(MacroSplit.grams(forCalories: 1875, goal: .lose).fatG == 65)
    }
}
