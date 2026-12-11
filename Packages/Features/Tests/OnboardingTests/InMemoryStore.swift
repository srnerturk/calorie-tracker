import Domain
import Foundation

struct StubError: Error {}

/// One fake behind every port the onboarding uses, recording what was saved.
actor InMemoryStore: UserProfileRepository, WeightEntryRepository, DailyTargetsRepository, OnboardingDraftRepository {
    private(set) var profiles: [UserProfile] = []
    private(set) var weights: [WeightEntry] = []
    private(set) var targets: [DailyTargets] = []
    private(set) var draft: OnboardingDraft?
    private let failsSaving: Bool

    init(draft: OnboardingDraft? = nil, failsSaving: Bool = false) {
        self.draft = draft
        self.failsSaving = failsSaving
    }

    func currentProfile() async throws -> UserProfile? {
        profiles.last
    }

    func save(_ profile: UserProfile) async throws {
        if failsSaving {
            throw StubError()
        }
        profiles.append(profile)
    }

    func latestEntry() async throws -> WeightEntry? {
        weights.last
    }

    func entries(in _: DateInterval) async throws -> [WeightEntry] {
        weights
    }

    func save(_ entry: WeightEntry) async throws {
        if failsSaving {
            throw StubError()
        }
        weights.append(entry)
    }

    func delete(id _: WeightEntry.ID) async throws {}

    func targets(effectiveOn _: Date) async throws -> DailyTargets? {
        targets.last
    }

    func save(_ targets: DailyTargets) async throws {
        if failsSaving {
            throw StubError()
        }
        self.targets.append(targets)
    }

    func loadDraft() async throws -> OnboardingDraft? {
        draft
    }

    func saveDraft(_ draft: OnboardingDraft) async throws {
        self.draft = draft
    }

    func clearDraft() async throws {
        draft = nil
    }
}
