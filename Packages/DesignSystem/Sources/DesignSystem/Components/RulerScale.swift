/// The ticks of a ``RulerPicker``: one per `step` across `range`, a labelled major tick every `majorEvery`.
struct RulerScale: Equatable {
    enum TickKind {
        case major
        case half
        case minor
    }

    let range: ClosedRange<Double>
    let step: Double
    let majorEvery: Int

    /// Steps per unit; works for steps such as 1, 0.5, 0.25 and 0.1 without floating-point drift.
    private var stepsPerUnit: Double {
        (1 / step).rounded()
    }

    var tickCount: Int {
        Int(((range.upperBound - range.lowerBound) / step).rounded()) + 1
    }

    func index(for value: Double) -> Int {
        let raw = Int(((value - range.lowerBound) / step).rounded())
        return min(max(raw, 0), tickCount - 1)
    }

    func value(at index: Int) -> Double {
        (range.lowerBound * stepsPerUnit + Double(index)) / stepsPerUnit
    }

    func kind(at index: Int) -> TickKind {
        if index.isMultiple(of: majorEvery) {
            return .major
        }
        if majorEvery.isMultiple(of: 2), (index % majorEvery) == majorEvery / 2 {
            return .half
        }
        return .minor
    }
}
