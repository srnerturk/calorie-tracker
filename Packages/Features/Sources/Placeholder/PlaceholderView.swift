import DesignSystem
import Domain
import SwiftUI

/// Temporary launch screen that exercises the design tokens. Removed when onboarding lands.
public struct PlaceholderView: View {
    @State private var viewModel: PlaceholderViewModel

    public init(viewModel: PlaceholderViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                Text("placeholder.title", bundle: .module)
                    .typography(.largeTitle)
                    .foregroundStyle(AppColor.textPrimary.color)

                planCard
                colorSwatches
                typeSamples
            }
            .padding(.horizontal, Spacing.mainScreenMargin)
            .padding(.vertical, Spacing.xl)
        }
        .background(AppColor.background.color)
        .task { await viewModel.load() }
    }

    private var planCard: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            switch viewModel.state {
            case .loading:
                ProgressView()
                    .tint(AppColor.accent.color)
            case .noPlan:
                cardText("placeholder.plan.none")
            case let .planReady(targets):
                Text("placeholder.plan.calories \(targets.calories)", bundle: .module)
                    .typography(.numericL)
                    .foregroundStyle(AppColor.accent.color)
            case .failed:
                cardText("placeholder.plan.failed")
            }
        }
        .frame(maxWidth: .infinity, minHeight: Layout.primaryButtonHeight, alignment: .leading)
        .padding(Spacing.m)
        .background(
            AppColor.surface.color,
            in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        )
        .cardElevation()
    }

    private func cardText(_ key: LocalizedStringKey) -> some View {
        Text(key, bundle: .module)
            .typography(.body)
            .foregroundStyle(AppColor.textSecondary.color)
    }

    private var colorSwatches: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: Layout.minTouchTarget), spacing: Spacing.xs)]) {
            ForEach(AppColor.allCases, id: \.self) { token in
                RoundedRectangle(cornerRadius: Radius.small, style: .continuous)
                    .fill(token.color)
                    .frame(height: Layout.minTouchTarget)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.small, style: .continuous)
                            .strokeBorder(AppColor.separator.color)
                    }
                    .accessibilityLabel(Text(verbatim: token.rawValue))
            }
        }
    }

    private var typeSamples: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("placeholder.sample.title", bundle: .module).typography(.title)
            Text("placeholder.sample.headline", bundle: .module).typography(.headline)
            Text("placeholder.sample.body", bundle: .module).typography(.body)
            Text("placeholder.sample.caption", bundle: .module).typography(.caption)
                .foregroundStyle(AppColor.textSecondary.color)
        }
        .foregroundStyle(AppColor.textPrimary.color)
    }
}

#if DEBUG
    private actor PreviewDailyTargetsRepository: DailyTargetsRepository {
        let targets: DailyTargets?

        init(targets: DailyTargets?) {
            self.targets = targets
        }

        func targets(effectiveOn _: Date) async throws -> DailyTargets? {
            targets
        }

        func save(_: DailyTargets) async throws {}
    }

    private let previewTargets = DailyTargets(
        id: UUID(), effectiveFrom: .now,
        calories: 1850, proteinG: 140, carbsG: 185, fatG: 60, waterMl: 2500,
        isManualOverride: false
    )

    #Preview("Plan var · açık") {
        PlaceholderView(viewModel: PlaceholderViewModel(
            targetsRepository: PreviewDailyTargetsRepository(targets: previewTargets)
        ))
    }

    #Preview("Plan yok · koyu") {
        PlaceholderView(viewModel: PlaceholderViewModel(
            targetsRepository: PreviewDailyTargetsRepository(targets: nil)
        ))
        .preferredColorScheme(.dark)
    }

    #Preview("Büyük yazı") {
        PlaceholderView(viewModel: PlaceholderViewModel(
            targetsRepository: PreviewDailyTargetsRepository(targets: previewTargets)
        ))
        .dynamicTypeSize(.accessibility2)
    }
#endif
