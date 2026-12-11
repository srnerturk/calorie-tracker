/// Keeps unfinished onboarding on the device so the user resumes where they left off (analysis §5).
public protocol OnboardingDraftRepository: Sendable {
    /// `nil` when onboarding has not started or has been completed.
    func loadDraft() async throws -> OnboardingDraft?
    func saveDraft(_ draft: OnboardingDraft) async throws
    func clearDraft() async throws
}
