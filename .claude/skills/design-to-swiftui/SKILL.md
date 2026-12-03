---
name: design-to-swiftui
description: How to turn a screen in design/ (Claude Design .dc.html exports) into native SwiftUI using DesignSystem tokens — reading the design, mapping values to tokens with no literal colors or numbers, when to create a shared component, localization, light/dark and Dynamic Type checks, previews. Use whenever building or changing any view.
---

# design-to-swiftui

## 1. Read the design

- The screen lives at `design/<id>-<Name>.dc.html` (e.g. `08-AnaSayfa.dc.html`, dark variant `08-AnaSayfa-Koyu.dc.html`). The HTML is a **visual spec, not code**: read the inline `style=` values and the `<script>` data arrays.
- The tokens and components are in `design/Stil-Ozeti.dc.html`. `design/canvas.json` holds the canvas notes.
- If a screen or state is missing, **ask; never invent a design**. Analysis governs content and rules, the design governs look (start prompt).

## 2. Map every value to a token

| Design value | Use |
|---|---|
| Hex color | `AppColor.<token>.color` (look the hex up in `Stil-Ozeti` or `AppColorTests.styleSummary`) |
| Font size / weight | `.typography(.title)`, `.typography(.body, weight: .semibold)` |
| 4/8/12/16/20/24 gaps | `Spacing.xxs … .xl`; screen margins `Spacing.onboardingScreenMargin` / `.mainScreenMargin` |
| Corner radius | `Radius.*` with `RoundedRectangle(cornerRadius:, style: .continuous)` |
| 56 button, 44 touch, ring 196/18, tab bar 88/64 | `Layout.*` |
| Card shadow | `.cardElevation()` |

- No `Color(red:…)`, hex values or magic numbers in feature code. If a value has no token (e.g. the greys `#D5D7D1`, `#9A9FA8`, `#E1E2DD`; radii 14 and 10), **ask** whether to map it to an existing token or add a new one. Add new tokens in DesignSystem, never locally. A new color also needs an entry in `AppColorTests`.
- CSS `box-shadow` blur ≈ 2 × SwiftUI `shadow(radius:)`.

## 3. Shared component or local view?

Create a component in `Packages/DesignSystem/Sources/DesignSystem/Components/` when the style summary lists it (buttons, selection card, chip, segmented control, list row, info card, stepper, ring, progress bar) **or** when a second screen needs it. Otherwise keep a `private` subview in the feature. Components take plain values and closures, never Domain types.

## 4. Text and localization

- All text goes in the target's `Localizable.xcstrings` (`Text("key", bundle: .module)`), translated into every language in `CFBundleLocalizations`. Do not hard-code text, even in previews.
- Numbers, dates, weights and energy go through `FormatStyle` / `Measurement` (`.formatted()`), never string concatenation. Use the catalog's **plural variations** for counts.
- Layout must survive longer translations: no fixed text widths; allow wrapping.

## 5. Check before done

- `#Preview` for: light, dark (`.preferredColorScheme(.dark)`), large text (`.dynamicTypeSize(.accessibility2)`), English (`.environment(\.locale, Locale(identifier: "en"))`).
- Compare light and dark against the `-Koyu` artboard when one exists.
- Every tappable element is at least `Layout.minTouchTarget` and has an `accessibilityLabel` when it shows no text. Decorative images use `.accessibilityHidden(true)`.
- Over-target and warning states use `AppColor.over`/`.overSoft`, never red (`destructive` is only for account deletion).
