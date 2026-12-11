---
name: data-layer
description: How to add a SwiftData model, its mapper and a repository implementation in the Data package, and how mock vs real external services (backend, HealthKit, RevenueCat, notifications) are separated and selected. Use whenever a task persists data or talks to an external service.
---

# data-layer

The Data package (`Packages/Data`, module **`DataLayer`**: a module named `Data` would shadow `Foundation.Data`) implements protocols declared in Domain. It is the only place that imports SwiftData, HealthKit, RevenueCat or URLSession. Example: `WaterEntry`.

## File tree

```
Packages/Data/Sources/DataLayer/
  Persistence/
    Models/WaterEntryRecord.swift           # @Model, internal
    Mappers/WaterEntryRecord+Domain.swift   # Record <-> Domain, internal
    Repositories/SwiftDataWaterEntryRepository.swift   # public, implements WaterEntryRepository
    PersistenceStore.swift                  # builds the ModelContainer (all models listed here)
  Services/<ServiceName>/
    Live<ServiceName>.swift                 # real client, e.g. LiveFoodAnalysisService
    Mock<ServiceName>.swift                 # delayed, realistic Turkish data
Packages/Data/Tests/DataLayerTests/SwiftDataWaterEntryRepositoryTests.swift
```

## Steps (test first)

1. **Test.** In `Tests/DataLayerTests/`, test through the Domain protocol against `PersistenceStore.inMemory()`. Cover save → fetch round-trip, replace-by-id, delete, and the day/interval filtering the protocol documents. The package also targets macOS, so `cd Packages/Data && swift test` runs the suite without a simulator (inside Claude Code's sandbox add `--disable-sandbox`). Shared fixtures: `Fixtures.swift`.
2. **Model.** Name it `<Entity>Record`, `@Model final class`, `internal`, and add it to `PersistenceStore.models`. `@Attribute(.unique) var id: UUID`. Store enums as `String`: conform the Domain enum to `StorageKeyed` in `Mappers/StorageKey.swift` (one switch to the key; decoding is derived and throws `StoredValueError` on an unknown key). **Never change a shipped key.**
3. **Mapper.** `convenience init(_ entity:)`, `func update(from:)` (when the repository replaces by id) and `func toDomain() throws -> Entity`. Records never leave the package.
4. **Repository.** A `public actor` initialised with `PersistenceStore`, holding its `ModelContainer` and creating a fresh `ModelContext(container)` inside each method (the context never leaves the actor; no `@ModelActor`, whose init would put SwiftData in the public API). Return Domain entities only. Day boundaries use an injected `Calendar`.
5. **Wire.** In `App/CompositionRoot/AppContainer.swift`, build it from the shared `PersistenceStore` and replace any stand-in.

Small non-relational state (e.g. the onboarding draft) can live in `UserDefaults` as a private `Codable` DTO using the same storage keys: see `Onboarding/UserDefaultsOnboardingDraftRepository.swift`. Hold a suite name, not a `UserDefaults` instance (it is not `Sendable`).

## Mock vs real external services

- The protocol lives in Domain (`Domain/Services/FoodAnalysisService.swift`), shaped after analysis §14 but in Domain terms (no HTTP or JSON types).
- `Live…` holds the HTTP client and DTOs (`Codable`, internal) plus mapping. Base URL from the `API_BASE_URL` xcconfig value, which the App reads and passes in. **The model API key never enters the app.**
- `Mock…` sleeps for a realistic delay (`try await Task.sleep(for: .seconds(2))`), returns Turkish dishes, and can simulate §8.6 errors.
- Select in the composition root only:

```swift
#if USE_MOCK_SERVICES          // set in Config/Debug.xcconfig
let foodAnalysis: FoodAnalysisService = MockFoodAnalysisService()
#else
let foodAnalysis: FoodAnalysisService = LiveFoodAnalysisService(baseURL: config.apiBaseURL)
#endif
```

## Rules

- SwiftData types never appear in Domain or Features signatures.
- Daily totals are computed, never stored (§13). `DailyTargets` are versioned: saving inserts a new version and never updates old ones.
- Apple Health denial must never break a flow (§19): adapters return empty or no-op, not errors that block the UI.
