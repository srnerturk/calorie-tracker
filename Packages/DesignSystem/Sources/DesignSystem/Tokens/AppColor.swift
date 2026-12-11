import SwiftUI

/// Color tokens from the style summary. Each has a light and a dark variant in `Colors.xcassets`.
/// Use these instead of literal colors anywhere in the UI.
public enum AppColor: String, CaseIterable, Sendable {
    /// Primary emphasis: buttons, calorie ring.
    case accent
    /// Selected card and badge background.
    case accentSoft
    /// Text and icons on `accentSoft`: selected chip, secondary button, positive feedback.
    case accentStrong
    /// Text and icons on `accent`: primary button, plan calorie card.
    case onAccent
    /// Screen background.
    case background
    /// Card and sheet.
    case surface
    /// Titles and values.
    case textPrimary
    /// Descriptions and labels.
    case textSecondary
    /// Lines and borders.
    case separator
    case protein
    case carbs
    case fat
    case water
    /// Target exceeded. Deliberately orange, never red.
    case over
    /// Exceeded or warning card background.
    case overSoft
    /// Low-confidence text.
    case warningText
    /// Account deletion only.
    case destructive
    /// Delete icon background.
    case destructiveSoft
    /// Stepper, search field, neutral box.
    case fill
    /// Unfilled part of progress bars, sliders and pending steps.
    case track
    /// Unselected radio and checkbox outline, ruler minor ticks, sheet grabber.
    case controlBorder
    /// Water icon box and info card background.
    case waterSoft
    case proteinSoft
    case carbsSoft
    case fatSoft

    public var color: Color {
        Color(rawValue, bundle: .module)
    }
}
