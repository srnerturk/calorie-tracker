import SwiftUI

/// Filled accent button, 56 pt: the main action of a screen.
public struct PrimaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        FilledButton(configuration: configuration, background: .accent, foreground: .onAccent)
    }
}

/// Soft accent button, 56 pt: a main action that should not dominate.
public struct SecondaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        FilledButton(configuration: configuration, background: .accentSoft, foreground: .accentStrong)
    }
}

/// Text-only button, 48 pt: the alternative below a primary button.
public struct TextButtonStyle: ButtonStyle {
    private let color: AppColor

    public init(color: AppColor) {
        self.color = color
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .typography(.body, weight: .semibold)
            .foregroundStyle(color.color)
            .frame(maxWidth: .infinity, minHeight: Layout.textButtonHeight)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? ButtonOpacity.pressed : 1)
    }
}

public extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle {
        PrimaryButtonStyle()
    }
}

public extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle {
        SecondaryButtonStyle()
    }
}

public extension ButtonStyle where Self == TextButtonStyle {
    static func text(_ color: AppColor = .textPrimary) -> TextButtonStyle {
        TextButtonStyle(color: color)
    }
}

enum ButtonOpacity {
    static let pressed = 0.8
    static let disabled = 0.4
}

private struct FilledButton: View {
    let configuration: ButtonStyleConfiguration
    let background: AppColor
    let foreground: AppColor
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .typography(.headline)
            .foregroundStyle(foreground.color)
            .frame(maxWidth: .infinity, minHeight: Layout.primaryButtonHeight)
            .background(background.color, in: RoundedRectangle(cornerRadius: Radius.button, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? ButtonOpacity.pressed : 1) : ButtonOpacity.disabled)
    }
}
