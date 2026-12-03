import DesignSystem
import SwiftUI
import Testing

/// Guards the asset catalog against the style summary (`design/Stil-Ozeti.dc.html`).
@Suite("AppColor")
struct AppColorTests {
    struct Expectation: Sendable, CustomTestStringConvertible {
        let token: AppColor
        let lightHex: UInt32
        let darkHex: UInt32
        var testDescription: String {
            token.rawValue
        }
    }

    static let styleSummary: [Expectation] = [
        .init(token: .accent, lightHex: 0x16824A, darkHex: 0x34C27A),
        .init(token: .accentSoft, lightHex: 0xEAF5EE, darkHex: 0x15301F),
        .init(token: .background, lightHex: 0xF7F7F4, darkHex: 0x0E0F11),
        .init(token: .surface, lightHex: 0xFFFFFF, darkHex: 0x1B1D21),
        .init(token: .textPrimary, lightHex: 0x15171A, darkHex: 0xF2F3F5),
        .init(token: .textSecondary, lightHex: 0x5B616B, darkHex: 0xA3A9B3),
        .init(token: .separator, lightHex: 0xECEDE8, darkHex: 0x2A2D33),
        .init(token: .protein, lightHex: 0x7C5CFF, darkHex: 0x9A80FF),
        .init(token: .carbs, lightHex: 0xF2B705, darkHex: 0xF5C431),
        .init(token: .fat, lightHex: 0xE5608A, darkHex: 0xF07AA0),
        .init(token: .water, lightHex: 0x2E7DE6, darkHex: 0x5AA2FF),
        .init(token: .over, lightHex: 0xF08A24, darkHex: 0xFFA04D),
        .init(token: .overSoft, lightHex: 0xFDF1E4, darkHex: 0x3A2A18),
        .init(token: .warningText, lightHex: 0xA04A07, darkHex: 0xFFB677),
        .init(token: .destructive, lightHex: 0xD92D20, darkHex: 0xFF6B5E),
        .init(token: .destructiveSoft, lightHex: 0xFDECEA, darkHex: 0x3A1D1B),
        .init(token: .fill, lightHex: 0xF1F2EE, darkHex: 0x24272C),
    ]

    @Test("Every token in the style summary is covered")
    func everyTokenIsCovered() {
        #expect(Set(Self.styleSummary.map(\.token)) == Set(AppColor.allCases))
    }

    @Test("Token resolves to the style summary value in both appearances", arguments: styleSummary)
    func matchesStyleSummary(_ expectation: Expectation) {
        expectResolved(expectation.token, in: .light, equals: expectation.lightHex)
        expectResolved(expectation.token, in: .dark, equals: expectation.darkHex)
    }

    private func expectResolved(_ token: AppColor, in scheme: ColorScheme, equals hex: UInt32) {
        var environment = EnvironmentValues()
        environment.colorScheme = scheme
        let actual = token.color.resolve(in: environment)
        let expected = Color.Resolved(
            colorSpace: .sRGB,
            red: Float((hex >> 16) & 0xFF) / 255,
            green: Float((hex >> 8) & 0xFF) / 255,
            blue: Float(hex & 0xFF) / 255
        )
        let tolerance: Float = 0.002
        #expect(abs(actual.red - expected.red) < tolerance, "\(token.rawValue) red in \(scheme)")
        #expect(abs(actual.green - expected.green) < tolerance, "\(token.rawValue) green in \(scheme)")
        #expect(abs(actual.blue - expected.blue) < tolerance, "\(token.rawValue) blue in \(scheme)")
        #expect(actual.opacity == 1, "\(token.rawValue) opacity in \(scheme)")
    }
}
