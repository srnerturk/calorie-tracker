import SwiftUI

/// Color tokens from the style summary. Each has a light and a dark variant in `Colors.xcassets`.
/// Use these instead of literal colors anywhere in the UI.
public enum AppColor: String, CaseIterable, Sendable {
    /// Primary emphasis: buttons, calorie ring.
    case accent
    /// Selected card and badge background.
    case accentSoft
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

    public var color: Color {
        Color(rawValue, bundle: .module)
    }
}
