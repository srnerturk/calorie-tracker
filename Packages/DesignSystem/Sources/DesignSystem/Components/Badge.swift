import SwiftUI

/// Small soft-accent label, e.g. "Önerilen" or the age under the date picker.
public struct Badge: View {
    private let text: Text

    public init(_ text: Text) {
        self.text = text
    }

    public var body: some View {
        text
            .typography(.footnote, weight: .bold)
            .foregroundStyle(AppColor.accentStrong.color)
            .padding(.horizontal, Spacing.s)
            .padding(.vertical, Spacing.xxs)
            .background(AppColor.accentSoft.color, in: RoundedRectangle(cornerRadius: Radius.badge, style: .continuous))
    }
}
