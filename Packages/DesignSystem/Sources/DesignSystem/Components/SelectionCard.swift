import SwiftUI

/// A single-choice option: leading icon, title, optional description and a radio indicator.
/// Selected: 2 pt accent border on `accentSoft` (style summary, "Seçim kartı").
public struct SelectionCard<Leading: View>: View {
    private let title: Text
    private let subtitle: Text?
    private let isSelected: Bool
    private let action: () -> Void
    private let leading: Leading

    public init(
        title: Text,
        subtitle: Text? = nil,
        isSelected: Bool,
        action: @escaping () -> Void,
        @ViewBuilder leading: () -> Leading
    ) {
        self.title = title
        self.subtitle = subtitle
        self.isSelected = isSelected
        self.action = action
        self.leading = leading()
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.s) {
                leading
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    title
                        .typography(.headline)
                        .foregroundStyle(AppColor.textPrimary.color)
                    subtitle?
                        .typography(.subheadline)
                        .foregroundStyle(AppColor.textSecondary.color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                SelectionIndicator(isSelected: isSelected)
            }
            .padding(Spacing.m)
            .selectableCardBackground(isSelected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// The rounded square that holds a selection card's icon.
public struct SelectionIconBox<Content: View>: View {
    private let background: AppColor
    private let content: Content

    public init(background: AppColor, @ViewBuilder content: () -> Content) {
        self.background = background
        self.content = content()
    }

    public var body: some View {
        content
            .frame(width: Layout.selectionIconBox, height: Layout.selectionIconBox)
            .background(background.color, in: RoundedRectangle(cornerRadius: Radius.button, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Radio indicator: filled accent circle with a check when selected, outlined otherwise.
public struct SelectionIndicator: View {
    private let isSelected: Bool

    public init(isSelected: Bool) {
        self.isSelected = isSelected
    }

    public var body: some View {
        ZStack {
            if isSelected {
                Circle().fill(AppColor.accent.color)
                Image(systemName: "checkmark")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(AppColor.onAccent.color)
            } else {
                Circle().strokeBorder(AppColor.controlBorder.color, lineWidth: SelectionBorder.width)
            }
        }
        .frame(width: Layout.selectionIndicator, height: Layout.selectionIndicator)
        .accessibilityHidden(true)
    }
}

public extension View {
    /// Card background for anything selectable: `accentSoft` with an accent border when selected,
    /// a plain elevated surface otherwise.
    func selectableCardBackground(isSelected: Bool) -> some View {
        modifier(SelectableCardBackground(isSelected: isSelected))
    }
}

enum SelectionBorder {
    static let width: CGFloat = 2
}

private struct SelectableCardBackground: ViewModifier {
    let isSelected: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        if isSelected {
            content
                .background(AppColor.accentSoft.color, in: shape)
                .overlay { shape.strokeBorder(AppColor.accent.color, lineWidth: SelectionBorder.width) }
        } else {
            content
                .background(AppColor.surface.color, in: shape)
                .cardElevation()
        }
    }
}
