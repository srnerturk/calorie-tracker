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

    // Onboarding illustrations (design Main, A09, A13, A14, 05, 06).

    /// Welcome screen: soft circle behind the plate.
    public static let welcomeHaloDiameter: CGFloat = 280
    /// Welcome screen: the plate.
    public static let welcomePlateDiameter: CGFloat = 220
    /// Large icon box at the top of a full-screen message (age limit).
    public static let heroIconBox: CGFloat = 96
    /// Icon box at the top of a sheet (unhealthy target).
    public static let sheetIconBox: CGFloat = 64
    /// Illustration tile in a "how it works" row.
    public static let stepIllustration: CGFloat = 84
    /// Numbered badge on an illustration tile.
    public static let stepNumberBadge: CGFloat = 26
    public static let preparingRingDiameter: CGFloat = 200
    public static let preparingRingLineWidth: CGFloat = 14
    public static let macroRingDiameter: CGFloat = 64
    public static let macroRingLineWidth: CGFloat = 7
    /// Two-column tile with a large number (exercise days).
    public static let numberTileHeight: CGFloat = 128
}
