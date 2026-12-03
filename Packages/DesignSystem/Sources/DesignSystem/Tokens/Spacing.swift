import CoreGraphics

/// Spacing scale from the style summary (pt): 4 · 8 · 12 · 16 · 20 · 24.
public enum Spacing {
    public static let xxs: CGFloat = 4
    public static let xs: CGFloat = 8
    public static let s: CGFloat = 12
    public static let m: CGFloat = 16
    public static let l: CGFloat = 20
    public static let xl: CGFloat = 24

    /// Horizontal screen margin on onboarding screens.
    public static let onboardingScreenMargin: CGFloat = 20
    /// Horizontal screen margin on the home screen and other main tabs.
    public static let mainScreenMargin: CGFloat = 16
}
