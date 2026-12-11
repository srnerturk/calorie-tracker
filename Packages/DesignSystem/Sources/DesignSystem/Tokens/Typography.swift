import SwiftUI

/// Type scale from the style summary (SF Pro). Sizes follow the design exactly and scale with
/// Dynamic Type relative to the closest system text style. Apply with `.typography(_:)`.
public enum Typography: Sendable {
    /// 88 / heavy, monospaced digits. Weight picker.
    case numericXL
    /// 44 / heavy, monospaced digits. Calorie ring.
    case numericL
    /// 34 / heavy. "Bugün".
    case largeTitle
    /// 32 / heavy. Onboarding titles.
    case title
    /// 22 / heavy. Section titles.
    case title2
    /// 17 / bold. Buttons, card titles.
    case headline
    /// 16 / regular (up to semibold). List rows.
    case body
    /// 15 / semibold. Secondary values.
    case callout
    /// 14 / regular. Descriptions.
    case subheadline
    /// 13 / semibold. Labels.
    case footnote
    /// 12 / semibold. Badges.
    case caption
    /// 11 / regular (up to bold). Tab bar, legal text.
    case caption2

    var size: CGFloat {
        switch self {
        case .numericXL: 88
        case .numericL: 44
        case .largeTitle: 34
        case .title: 32
        case .title2: 22
        case .headline: 17
        case .body: 16
        case .callout: 15
        case .subheadline: 14
        case .footnote: 13
        case .caption: 12
        case .caption2: 11
        }
    }

    var weight: Font.Weight {
        switch self {
        case .numericXL, .numericL, .largeTitle, .title, .title2: .heavy
        case .headline: .bold
        case .callout, .footnote, .caption: .semibold
        case .body, .subheadline, .caption2: .regular
        }
    }

    var relativeTextStyle: Font.TextStyle {
        switch self {
        case .numericXL, .numericL, .largeTitle: .largeTitle
        case .title: .title
        case .title2: .title2
        case .headline: .headline
        case .body: .body
        case .callout: .callout
        case .subheadline: .subheadline
        case .footnote: .footnote
        case .caption: .caption
        case .caption2: .caption2
        }
    }

    /// Letter spacing in pt, from the design's CSS `letter-spacing`.
    var tracking: CGFloat {
        switch self {
        case .numericXL: -3
        case .numericL: -1.5
        case .largeTitle: -0.8
        case .title: -0.7
        case .title2: -0.4
        default: 0
        }
    }

    var usesMonospacedDigits: Bool {
        switch self {
        case .numericXL, .numericL: true
        default: false
        }
    }
}

public extension View {
    /// Applies a type-scale style. Pass `weight` only where the design allows a range (e.g. body 400–600).
    func typography(_ style: Typography, weight: Font.Weight? = nil) -> some View {
        modifier(TypographyModifier(style: style, weight: weight))
    }
}

private struct TypographyModifier: ViewModifier {
    let style: Typography
    let weight: Font.Weight?
    @ScaledMetric private var size: CGFloat

    init(style: Typography, weight: Font.Weight?) {
        self.style = style
        self.weight = weight
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.relativeTextStyle)
    }

    func body(content: Content) -> some View {
        let font = Font.system(size: size, weight: weight ?? style.weight)
        content
            .font(style.usesMonospacedDigits ? font.monospacedDigit() : font)
            .tracking(style.tracking)
    }
}
