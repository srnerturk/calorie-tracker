# Calorie Tracker (code name)

iOS calorie, macro and water tracker: personal plan from onboarding, photo-based AI food logging, hard paywall. SwiftUI, iOS 17+, iPhone portrait only, Swift 6 strict concurrency. Languages: Turkish (primary market) and English (fallback for unsupported device languages), built to add more.

## Sources of truth

- `docs/kalori-takip-mvp-is-analizi.md`: business rules, formulas, safety thresholds, data model (§13), API (§14).
- `design/`: visual spec (`*.dc.html` exports, tokens in `Stil-Ozeti.dc.html`). Rebuild natively; never port HTML.
- `docs/claude-code-start-prompt.md`: technical decisions and the per-phase workflow (plan → approval → code → verify → summary).
- Conflict: the analysis wins for rules and content, the design wins for look. If neither covers a decision, ask before coding.

## Layout

```
App/                    @main, AppRootView, CompositionRoot/ (the only place that picks implementations)
Packages/Domain         entities, use cases, repository/service protocols. Foundation only.
Packages/Data           module DataLayer: SwiftData, API client, HealthKit/RevenueCat/notification adapters
Packages/DesignSystem   color/type/spacing/radius/layout tokens, shared components
Packages/Features       one target per feature, plus Navigation (Route, AppRouter)
Config/                 xcconfigs; Secrets.xcconfig is git-ignored (copy the .example)
scripts/                verify.sh, check_localizations.py
project.yml             XcodeGen; the .xcodeproj is generated, never committed
```

## Layer rules

- Dependencies point inward: Features → Domain + DesignSystem; Data → Domain; App → all. Domain depends on nothing.
- Features never import DataLayer, SwiftData, HealthKit or networking. Views hold no business logic.
- Dependencies are passed through `init`, wired in `AppContainer`. No DI library, no singletons, no Combine.
- Test first (Swift Testing). Mock only at protocol boundaries. No force unwrap or `try!` outside tests.
- No literal colors, sizes or user-facing strings in feature code: use tokens and String Catalogs.

## Skills: read the relevant ones before each task

| Task | Skill |
|---|---|
| Finishing any task | `verify` |
| New screen, flow or feature module | `new-feature` |
| Building or changing a view from `design/` | `design-to-swiftui` |
| Any calculation, threshold or validation | `domain-rules` |
| Persistence, backend, HealthKit, RevenueCat, notifications | `data-layer` |
| Any user-visible text, formatting or a new language | `localization` |

If a skill turns out wrong or incomplete, update it at the end of the task and say so in the summary.
