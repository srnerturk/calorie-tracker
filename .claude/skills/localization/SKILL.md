---
name: localization
description: How user-facing text, formatting and supported languages work (Turkish + English today, more later) — adding strings to String Catalogs, plural and format rules, and the checklist for adding a new language. Use whenever adding or changing any user-visible text, or adding a language.
---

# localization

## Principles

- **The single list of supported languages** is `App/Resources/Info.plist` › `CFBundleLocalizations` (now `en`, `tr`). iOS picks a Swift package's language from this list, so a language missing here never shows, even when the catalogs contain it.
- `scripts/check_localizations.py` (run by `verify`) fails if any key in any `*.xcstrings` lacks a translated value for one of these languages.
- **English is the fallback** (development region, `options.developmentLanguage: en` in `project.yml`), so a device in an unsupported language sees English. Every `*.xcstrings` uses `"sourceLanguage" : "en"` and every package with resources uses `defaultLocalization: "en"`. Turkish is still the primary market and product language: write Turkish copy first, but both translations are required.
- Domain holds no user-facing text. Enum labels (`Goal`, `ActivityLevel` …) are mapped to string keys in the feature that shows them.

## Adding text

1. Choose a semantic key: `<feature>.<area>.<element>`, e.g. `onboarding.goal.lose.title`. Never use a sentence as the key.
2. In code: `Text("onboarding.goal.lose.title", bundle: .module)`; for a non-`Text` API, `String(localized: "key", bundle: .module)`. Interpolate typed values: `Text("home.calories.left \(remaining)", bundle: .module)` → key `home.calories.left %lld`.
3. In the target's `Resources/Localizable.xcstrings`, add the key with a `comment` (context for translators) and a `translated` value for **every** supported language.
4. Counts use **plural variations** (`"variations": { "plural": { "one": …, "other": … } }`), even though Turkish does not inflect for number.

## Formatting

Never build numbers, dates or units by string concatenation:
- Energy and weight: `Measurement(value:unit:).formatted(...)`, respecting `UserProfile.unitSystem`.
- Dates: `date.formatted(.dateTime.day().month())`.
- Decimals: `value.formatted(.number.precision(.fractionLength(0...1)))` (Turkish uses a decimal comma).

## Adding a language (e.g. German)

1. Add `<string>de</string>` to `CFBundleLocalizations`.
2. Add `de` translations to every `*.xcstrings`. `python3 scripts/check_localizations.py` lists what is missing.
3. Add an English-and-German preview check for the longest screens (`.environment(\.locale, Locale(identifier: "de"))`).
4. Run `verify`.
