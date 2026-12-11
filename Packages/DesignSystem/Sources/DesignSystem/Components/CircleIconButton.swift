import SwiftUI

/// 44 pt round surface button with an SF Symbol, e.g. back. Always pass a label: it shows no text.
public struct CircleIconButton: View {
    private let systemImage: String
    private let accessibilityLabel: Text
    private let action: () -> Void

    public init(systemImage: String, accessibilityLabel: Text, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(AppColor.textPrimary.color)
                .frame(width: Layout.minTouchTarget, height: Layout.minTouchTarget)
                .background(AppColor.surface.color, in: Circle())
                .cardElevation(cornerRadius: Layout.minTouchTarget / 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}
