import SwiftUI

/// Segmented control in the style summary look: `separator` well, selected segment on `surface`.
public struct SegmentedPicker<Value: Hashable>: View {
    private let options: [Value]
    @Binding private var selection: Value
    private let label: (Value) -> Text

    public init(options: [Value], selection: Binding<Value>, label: @escaping (Value) -> Text) {
        self.options = options
        _selection = selection
        self.label = label
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                segment(option)
            }
        }
        .padding(Spacing.xxs)
        .background(AppColor.separator.color, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
    }

    private func segment(_ option: Value) -> some View {
        let isSelected = option == selection
        return Button { selection = option } label: {
            label(option)
                .typography(.callout, weight: isSelected ? .bold : .semibold)
                .foregroundStyle((isSelected ? AppColor.textPrimary : AppColor.textSecondary).color)
                .frame(minWidth: Layout.selectionIconBox * 2, minHeight: Layout.segmentHeight)
                .background {
                    if isSelected {
                        RoundedRectangle(cornerRadius: Radius.small, style: .continuous)
                            .fill(AppColor.surface.color)
                            .cardElevation(cornerRadius: Radius.small)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
