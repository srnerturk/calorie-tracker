#if DEBUG
    import Domain
    import Foundation
    import SwiftUI

    /// In-memory ports so previews can open onboarding on any screen.
    private actor PreviewStore: UserProfileRepository, WeightEntryRepository, DailyTargetsRepository,
        OnboardingDraftRepository
    {
        private var draft: OnboardingDraft?

        init(draft: OnboardingDraft?) {
            self.draft = draft
        }

        func currentProfile() async throws -> UserProfile? {
            nil
        }

        func save(_: UserProfile) async throws {}
        func latestEntry() async throws -> WeightEntry? {
            nil
        }

        func entries(in _: DateInterval) async throws -> [WeightEntry] {
            []
        }

        func save(_: WeightEntry) async throws {}
        func delete(id _: WeightEntry.ID) async throws {}
        func targets(effectiveOn _: Date) async throws -> DailyTargets? {
            nil
        }

        func save(_: DailyTargets) async throws {}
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

    private struct PreviewAnalytics: AnalyticsTracker {
        func track(_: AnalyticsEvent) {}
    }

    @MainActor
    private func onboardingPreview(at step: OnboardingStep?, goal: Goal = .lose) -> OnboardingFlowView {
        var answers = OnboardingAnswers()
        answers.selectGoal(goal)
        answers.sex = .male
        answers.birthDate = Calendar.current.date(byAdding: .year, value: -34, to: .now)
        answers.heightCm = 178
        answers.currentWeightKg = 82
        answers.targetWeightKg = goal == .lose ? 74 : nil
        answers.activityLevel = .moderatelyActive
        answers.exerciseFrequency = .threeToFourDays
        answers.dietPreference = .standard
        answers.obstacles = [.snacking, .time]
        let store = PreviewStore(draft: step.map { OnboardingDraft(answers: answers, currentStep: $0) })
        let viewModel = OnboardingViewModel(
            drafts: store,
            completeOnboarding: CompleteOnboarding(profiles: store, weights: store, targets: store, drafts: store),
            analytics: PreviewAnalytics(),
            onFinished: {}
        )
        // Brand name from APP_DISPLAY_NAME; not translated.
        return OnboardingFlowView(viewModel: viewModel, appName: "Kalori")
    }

    #Preview("Karşılama") { onboardingPreview(at: nil) }
    #Preview("Hedef · koyu") { onboardingPreview(at: .goal).preferredColorScheme(.dark) }
    #Preview("Doğum tarihi") { onboardingPreview(at: .birthDate) }
    #Preview("Boy · büyük yazı") { onboardingPreview(at: .height).dynamicTypeSize(.accessibility2) }
    #Preview("Hedef kilo") { onboardingPreview(at: .targetWeight) }
    #Preview("Aktivite · İngilizce") {
        onboardingPreview(at: .activity).environment(\.locale, Locale(identifier: "en"))
    }

    #Preview("Hız") { onboardingPreview(at: .pace) }
    #Preview("Hız · koyu") { onboardingPreview(at: .pace).preferredColorScheme(.dark) }
    #Preview("Egzersiz") { onboardingPreview(at: .exercise) }
    #Preview("Zorluklar · büyük yazı") { onboardingPreview(at: .obstacles).dynamicTypeSize(.accessibility2) }
    #Preview("Nasıl çalışır") { onboardingPreview(at: .howItWorks) }
    #Preview("Plan sonucu") { onboardingPreview(at: .planResult) }
    #Preview("Plan sonucu · koyu · İngilizce") {
        onboardingPreview(at: .planResult).preferredColorScheme(.dark).environment(\.locale, Locale(identifier: "en"))
    }
#endif
