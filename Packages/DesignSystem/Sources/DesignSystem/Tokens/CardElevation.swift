import SwiftUI

public extension View {
    /// Card depth from the style summary: a soft shadow in light mode (y 2, blur 12, black 6%);
    /// no shadow in dark mode, a 1 pt white 4% outline instead. SwiftUI's shadow radius is half the CSS blur.
    func cardElevation(cornerRadius: CGFloat = Radius.card) -> some View {
        modifier(CardElevationModifier(cornerRadius: cornerRadius))
    }
}

private struct CardElevationModifier: ViewModifier {
    let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        switch colorScheme {
        case .dark:
            content.overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.04), lineWidth: 1)
            }
        default:
            content.shadow(color: .black.opacity(0.06), radius: 6, y: 2)
        }
    }
}
