---
name: new-feature
description: Step-by-step recipe for adding a feature (screen or flow) — a Features target, view model and view, use case and repository protocol in Domain, composition-root wiring, a Route, and tests. Use whenever a task adds a new screen, flow, or feature module.
---

# new-feature

Example throughout: **WaterTracking** (analysis §9.1). Read the matching analysis section and design screen first; also use `design-to-swiftui` for the view, `domain-rules` for any rule, `data-layer` for persistence.

## Target file tree

```
Packages/Domain/Sources/Domain/
  Entities/WaterEntry.swift                     # exists (Section 13)
  Repositories/WaterEntryRepository.swift       # exists; add methods only if the feature needs them
  UseCases/AddWater.swift                       # new: one use case = one behavior
Packages/Domain/Tests/DomainTests/AddWaterTests.swift
Packages/Features/Sources/WaterTracking/
  WaterViewModel.swift
  WaterView.swift
  Resources/Localizable.xcstrings
Packages/Features/Tests/WaterTrackingTests/WaterViewModelTests.swift
App/CompositionRoot/AppContainer.swift          # add makeWaterViewModel()
```

## Steps (test first at every step)

1. **Domain use case.** Write `AddWaterTests` first, against a stub repository defined in the test file. Then write `AddWater`: a `struct` with its dependencies passed to `init` and `func callAsFunction(...) async throws`. No Apple frameworks except Foundation.
2. **Features target.** In `Packages/Features/Package.swift`, add the product, a `.target(name: "WaterTracking", dependencies: [Domain, DesignSystem], resources: [.process("Resources")])` and a `.testTarget`. Never depend on `DataLayer` from Features.
3. **View model.** Write `WaterViewModelTests` first (Swift Testing, `@MainActor`, stub repository or use case; pattern: `PlaceholderViewModelTests`). Then the view model is a `@MainActor @Observable public final class` that takes dependencies through `init` and exposes a single `State` enum plus intent methods (`func add(ml:) async`). No SwiftUI import.
4. **View.** `public struct WaterView: View` holding `@State private var viewModel`, plus previews for light, dark and large Dynamic Type. Follow `design-to-swiftui`.
5. **Strings.** Add keys to the target's `Localizable.xcstrings` with **every** language in `CFBundleLocalizations` (`tr`, `en`). Use semantic keys (`water.add.button`), never a sentence as the key.
6. **Wiring.** In `AppContainer`, build the concrete repository (from Data, or a mock under `#if USE_MOCK_SERVICES`) and add `makeWaterViewModel()`. Add the product to `targets.CalorieTracker.dependencies` and the test target to `schemes.CalorieTracker.test.targets` in `project.yml`.
   - Pass ports, not concrete types, and an `analytics: AnalyticsTracker` when the analysis (§17) lists events for the feature. Test events with a recording tracker in the test target.
   - Create view models once in `AppRootView.init` into `@State`, never inside `body` or a view builder closure.
   - **A whole-screen stage of the launch flow** (like onboarding, paywall, permission setup) is not a `Route`: give its view model an `onFinished`/`onAccessGranted` closure, wire it to `launchViewModel.stepFinished()`, and let `AccessPolicy` (Domain) decide what comes next. Add a case to `AppAccess` and `LaunchViewModel.State` if the stage is new.
7. **Navigation (pushed screens only).** Add `case water` to `Route` in `Navigation/AppRouter.swift`, then in `AppRootView` add `.navigationDestination(for: Route.self) { route in switch route { case .water: WaterView(...) } }` (the first route adds the modifier itself). Sheets and full-screen covers stay local to the presenting view.
8. Run `verify`.

## Rules

- One `State` enum per view model. Views render state and never hold business logic.
- A view model talks to use cases or repository protocols only, never to SwiftData, HealthKit or the network.
- Do not prepare future features. Add a protocol method only when this feature calls it.
