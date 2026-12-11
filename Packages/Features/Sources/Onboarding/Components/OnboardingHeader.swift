import DesignSystem
import Domain
import SwiftUI

/// Back button, progress bar and "n/total" counter at the top of a question screen.
struct OnboardingHeader: View {
    let progress: OnboardingProgress?
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Spacing.s) {
            CircleIconButton(
                systemImage: "chevron.left",
                accessibilityLabel: Text("onboarding.back", bundle: .module),
                action: onBack
            )
            if let progress {
                ProgressBar(fraction: Double(progress.position) / Double(progress.total))
                Text("onboarding.progress \(progress.position) \(progress.total)", bundle: .module)
                    .typography(.footnote)
                    .foregroundStyle(AppColor.textSecondary.color)
                    .monospacedDigit()
                    .accessibilityLabel(
                        Text(
                            "onboarding.progress.accessibility \(progress.position) \(progress.total)",
                            bundle: .module
                        )
                    )
            } else {
                Spacer()
            }
        }
        .frame(minHeight: Layout.minTouchTarget)
    }
}
