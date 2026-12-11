import CoreGraphics

/// Fixed component dimensions from the style summary (pt).
public enum Layout {
    public static let primaryButtonHeight: CGFloat = 56
    /// Minimum tappable area in both dimensions.
    public static let minTouchTarget: CGFloat = 44
    public static let calorieRingDiameter: CGFloat = 196
    public static let calorieRingLineWidth: CGFloat = 18
    /// Tab bar height including the home indicator.
    public static let tabBarHeight: CGFloat = 88
    public static let cameraButtonSize: CGFloat = 64

    /// Secondary text-only button below a primary button.
    public static let textButtonHeight: CGFloat = 48
    /// Icon box on a selection card.
    public static let selectionIconBox: CGFloat = 52
    /// Radio indicator on a selection card.
    public static let selectionIndicator: CGFloat = 26
    public static let progressBarHeight: CGFloat = 6
    public static let segmentHeight: CGFloat = 40
    /// Info card icon.
    public static let infoIcon: CGFloat = 18
}
