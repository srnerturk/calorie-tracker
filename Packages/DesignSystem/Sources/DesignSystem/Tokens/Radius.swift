import CoreGraphics

/// Corner radii from the style summary (pt). Use with `RoundedRectangle(cornerRadius:style: .continuous)`.
public enum Radius {
    /// Bottom sheet top corners.
    public static let sheet: CGFloat = 28
    /// Main cards.
    public static let card: CGFloat = 20
    /// Subscription package and small cards.
    public static let smallCard: CGFloat = 18
    /// Primary button, date strip, icon box.
    public static let button: CGFloat = 16
    /// Info card, segmented control, stepper (style summary components).
    public static let control: CGFloat = 14
    /// Small box, stepper.
    public static let small: CGFloat = 12
    /// Badge.
    public static let badge: CGFloat = 8
}
