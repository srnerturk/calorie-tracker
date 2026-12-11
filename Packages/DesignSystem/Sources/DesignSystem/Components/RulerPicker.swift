import SwiftUI

/// Horizontal scrolling ruler for height and weight: ticks scroll under a fixed accent marker
/// (design A03, 03, A04). VoiceOver adjusts it one step at a time.
public struct RulerPicker: View {
    @Binding private var value: Double
    private let scale: RulerScale
    private let label: (Double) -> String
    private let accessibilityLabel: Text
    @State private var position: Int?

    /// - Parameters:
    ///   - majorEvery: ticks between labelled major ticks; half-way ticks are drawn taller.
    ///   - label: text under a major tick, e.g. "82".
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double,
        majorEvery: Int,
        accessibilityLabel: Text,
        label: @escaping (Double) -> String
    ) {
        _value = value
        scale = RulerScale(range: range, step: step, majorEvery: majorEvery)
        self.label = label
        self.accessibilityLabel = accessibilityLabel
        _position = State(initialValue: scale.index(for: value.wrappedValue))
    }

    public var body: some View {
        GeometryReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: Metrics.tickSpacing) {
                    ForEach(0 ..< scale.tickCount, id: \.self) { index in
                        tick(at: index)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, (proxy.size.width - Metrics.tickWidth) / 2, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $position, anchor: .center)
            .overlay(alignment: .top) { marker }
            .mask(edgeFade)
        }
        .frame(height: Metrics.height)
        .onChange(of: position) { _, newPosition in
            guard let newPosition else { return }
            value = scale.value(at: newPosition)
        }
        .onChange(of: value) { _, newValue in
            let index = scale.index(for: newValue)
            if index != position {
                position = index
            }
        }
        .sensoryFeedback(.selection, trigger: position)
        .accessibilityElement()
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(Text(verbatim: label(value)))
        .accessibilityAdjustableAction { direction in
            let current = scale.index(for: value)
            let next = direction == .increment ? current + 1 : current - 1
            value = scale.value(at: min(max(next, 0), scale.tickCount - 1))
        }
    }

    private func tick(at index: Int) -> some View {
        let kind = scale.kind(at: index)
        return Capsule()
            .fill((kind == .major ? AppColor.textPrimary : AppColor.controlBorder).color)
            .frame(width: Metrics.tickWidth, height: Metrics.tickHeight(kind))
            .frame(height: Metrics.height, alignment: .top)
            .overlay(alignment: .top) {
                if kind == .major {
                    Text(verbatim: label(scale.value(at: index)))
                        .typography(.footnote)
                        .foregroundStyle(AppColor.textSecondary.color)
                        .fixedSize()
                        .offset(y: Metrics.labelOffset)
                }
            }
            .id(index)
    }

    private var marker: some View {
        Capsule()
            .fill(AppColor.accent.color)
            .frame(width: Metrics.markerWidth, height: Metrics.markerHeight)
            .offset(y: -Metrics.markerOverhang)
    }

    private var edgeFade: some View {
        LinearGradient(
            stops: [
                .init(color: .clear, location: 0),
                .init(color: .black, location: Metrics.fadeFraction),
                .init(color: .black, location: 1 - Metrics.fadeFraction),
                .init(color: .clear, location: 1),
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    /// Ruler geometry from the design (A03): 2 pt ticks 6 pt apart, ticks 44/30/18 tall, 4×58 marker.
    private enum Metrics {
        static let height: CGFloat = 96
        static let tickWidth: CGFloat = 2
        static let tickSpacing: CGFloat = 6
        static let labelOffset: CGFloat = 54
        static let markerWidth: CGFloat = 4
        static let markerHeight: CGFloat = 58
        static let markerOverhang: CGFloat = 4
        static let fadeFraction = 0.2

        static func tickHeight(_ kind: RulerScale.TickKind) -> CGFloat {
            switch kind {
            case .major: 44
            case .half: 30
            case .minor: 18
            }
        }
    }
}
