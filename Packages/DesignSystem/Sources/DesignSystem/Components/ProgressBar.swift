import SwiftUI

/// Thin accent bar on a `track`, e.g. onboarding progress.
public struct ProgressBar: View {
    private let fraction: Double

    public init(fraction: Double) {
        self.fraction = min(max(fraction, 0), 1)
    }

    public var body: some View {
        Capsule()
            .fill(AppColor.track.color)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(AppColor.accent.color)
                        .frame(width: proxy.size.width * fraction)
                }
            }
            .frame(height: Layout.progressBarHeight)
            .animation(.easeInOut, value: fraction)
    }
}
