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

1. **Test.** Add a `DataLayerTests` target (and add it to `project.yml`'s test scheme) on first use. Test through the Domain protocol against an in-memory store: `ModelConfiguration(isStoredInMemoryOnly: true)`. Cover save → fetch round-trip, replace-by-id, delete, and the day/interval filtering the protocol documents.
2. **Model.** Name it `<Entity>Record`, `@Model final class`, `internal`. Store enums as `String` raw values defined **in the mapper**, not on the Domain enum. `@Attribute(.unique) var id: UUID`.
3. **Mapper.** `init(_ entity:)`, `func update(from:)` and `func toDomain() throws -> Entity` (throw on unknown raw values). Records never leave the package.
4. **Repository.** A `public actor` that holds a `ModelContainer` and creates its own `ModelContext` (or a `@ModelActor`). Return Domain entities only. Day boundaries use an injected `Calendar`.
5. **Wire.** In `App/CompositionRoot/AppContainer.swift`, replace the stand-in (e.g. `UnconfiguredDailyTargetsRepository`) with the real repository, and delete the stand-in.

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
