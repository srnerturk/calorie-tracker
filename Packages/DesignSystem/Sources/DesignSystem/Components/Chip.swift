import SwiftUI

/// Multi-select capsule, 44 pt high (style summary, "Chip").
public struct Chip: View {
    private let title: Text
    private let isSelected: Bool
    private let action: () -> Void

    public init(title: Text, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xxs) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.footnote.weight(.bold))
                        .accessibilityHidden(true)
                }
                title
            }
            .typography(.callout, weight: isSelected ? .bold : .semibold)
            .foregroundStyle((isSelected ? AppColor.accentStrong : AppColor.textPrimary).color)
            .padding(.horizontal, Spacing.m)
            .frame(minHeight: Layout.minTouchTarget)
            .background((isSelected ? AppColor.accentSoft : AppColor.surface).color, in: Capsule())
            .overlay {
                Capsule().strokeBorder(
                    (isSelected ? AppColor.accent : AppColor.separator).color, lineWidth: SelectionBorder.width
                )
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
