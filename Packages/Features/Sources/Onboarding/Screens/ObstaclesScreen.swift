import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 12 (design A08): optional multi-select, kept for future reminder copy.
struct ObstaclesScreen: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        let count = viewModel.answers.obstacles.count
        QuestionScreen(
            viewModel: viewModel, step: .obstacles,
            title: Text("onboarding.obstacles.title", bundle: .module),
            subtitle: Text("onboarding.obstacles.subtitle", bundle: .module),
            continueTitle: count == 0
                ? Text("onboarding.continue", bundle: .module)
                : Text("onboarding.obstacles.continue \(count)", bundle: .module)
        ) {
            FlowLayout(spacing: Spacing.xs) {
                ForEach(Obstacle.allCases, id: \.self) { obstacle in
                    Chip(
                        title: obstacle.title,
                        isSelected: viewModel.answers.obstacles.contains(obstacle),
                        action: { viewModel.toggleObstacle(obstacle) }
                    )
                }
            }
        }
    }
}

/// Wraps chips onto as many lines as needed.
private struct FlowLayout: SwiftUI.Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: LayoutSubviews, cache _: inout ()) -> CGSize {
        let rows = rows(for: subviews, width: proposal.width ?? .infinity)
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: LayoutSubviews, cache _: inout ()) {
        var y = bounds.minY
        for row in rows(for: subviews, width: bounds.width) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func rows(for subviews: LayoutSubviews, width: CGFloat) -> [Row] {
        var rows: [Row] = [Row()]
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = rows[rows.count - 1].indices.isEmpty ? size.width : rows[rows.count - 1].width + spacing + size
                .width
            if needed > width, !rows[rows.count - 1].indices.isEmpty {
                rows.append(Row())
            }
            var row = rows[rows.count - 1]
            row.width = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            row.height = max(row.height, size.height)
            row.indices.append(index)
            rows[rows.count - 1] = row
        }
        return rows
    }
}
