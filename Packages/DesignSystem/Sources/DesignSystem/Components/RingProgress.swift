import SwiftUI

/// Circular progress starting at 12 o'clock: the calorie ring, macro rings and the plan-preparing ring.
public struct RingProgress: View {
    private let fraction: Double
    private let color: AppColor
    private let trackColor: AppColor
    private let lineWidth: CGFloat

    public init(fraction: Double, color: AppColor, trackColor: AppColor = .track, lineWidth: CGFloat) {
        self.fraction = min(max(fraction, 0), 1)
        self.color = color
        self.trackColor = trackColor
        self.lineWidth = lineWidth
    }

    public var body: some View {
        ZStack {
            Circle().stroke(trackColor.color, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(color.color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(lineWidth / 2)
        .accessibilityHidden(true)
    }
}
