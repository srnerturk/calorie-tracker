import SwiftUI

/// Short note with an icon: information, warning (orange, never red) or positive feedback.
/// Style summary, "Bilgi kartları": radius 14, padding 12/14, icon 18.
public struct InfoCard: View {
    public enum Kind: Sendable {
        case info
        case warning
        case positive
    }

    private let kind: Kind
    private let systemImage: String
    private let title: Text?
    private let message: Text

    public init(_ kind: Kind, systemImage: String, title: Text? = nil, message: Text) {
        self.kind = kind
        self.systemImage = systemImage
        self.title = title
        self.message = message
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Image(systemName: systemImage)
                .font(.system(size: Layout.infoIcon, weight: .semibold))
                .foregroundStyle(palette.icon.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                title?
                    .typography(.body, weight: .bold)
                    .foregroundStyle(palette.text.color)
                message
                    .typography(.subheadline)
                    .foregroundStyle(palette.text.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Spacing.s)
        .padding(.horizontal, Spacing.m)
        .background(palette.background.color, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var palette: Palette {
        switch kind {
        case .info: Palette(background: .waterSoft, icon: .water, text: .textPrimary)
        case .warning: Palette(background: .overSoft, icon: .over, text: .warningText)
        case .positive: Palette(background: .accentSoft, icon: .accent, text: .accentStrong)
        }
    }

    private struct Palette {
        let background: AppColor
        let icon: AppColor
        let text: AppColor
    }
}
