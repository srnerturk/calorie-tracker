@testable import DesignSystem
import Testing

/// Letter spacing from the onboarding artboards (CSS `letter-spacing`, px = pt).
@Suite("Typography")
struct TypographyTests {
    @Test(
        "Large display styles are tightened as in the design",
        arguments: [
            (Typography.numericXL, -3.0), (.numericL, -1.5), (.largeTitle, -0.8), (.title, -0.7), (.title2, -0.4),
        ]
    )
    func tightenedStyles(style: Typography, tracking: Double) {
        #expect(style.tracking == tracking)
    }

    @Test("Text styles keep the system spacing", arguments: [Typography.headline, .body, .callout, .caption2])
    func textStylesUntouched(style: Typography) {
        #expect(style.tracking == 0)
    }
}
