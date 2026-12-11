import Domain
import Foundation
import Testing

@Suite("ResolveAppAccess")
struct ResolveAppAccessTests {
    @Test("Combines the profile, subscription and setup progress")
    func combines() async throws {
        let resolve = ResolveAppAccess(
            profiles: StubProfiles(hasProfile: true),
            subscriptions: StubSubscriptions(status: .trial(endsAt: .distantFuture)),
            setupProgress: StubSetupProgress(completed: true)
        )

        #expect(try await resolve() == .full)
    }

    @Test("Does not ask for the subscription before onboarding")
    func noSubscriptionCheckWithoutProfile() async throws {
        let subscriptions = StubSubscriptions(status: .notSubscribed)
        let resolve = ResolveAppAccess(
            profiles: StubProfiles(hasProfile: false), subscriptions: subscriptions,
            setupProgress: StubSetupProgress(completed: false)
        )

        #expect(try await resolve() == .onboarding)
        #expect(await subscriptions.statusRequests == 0)
    }

    @Test("A subscription that cannot be read counts as unknown")
    func unreadableSubscription() async throws {
        let resolve = ResolveAppAccess(
            profiles: StubProfiles(hasProfile: true), subscriptions: StubSubscriptions(failing: true),
            setupProgress: StubSetupProgress(completed: true)
        )

        #expect(try await resolve() == .readOnly)
    }
}

@Suite("ScheduleTrialReminder")
struct ScheduleTrialReminderTests {
    private let now = Date(timeIntervalSince1970: 1_796_000_000)
    private let calendar = Calendar(identifier: .gregorian)

    @Test("During a trial, schedules the reminder the policy gives")
    func schedulesDuringTrial() async throws {
        let trialEnd = now.addingTimeInterval(7 * 86400)
        let scheduler = RecordingScheduler()

        try await makeUseCase(status: .trial(endsAt: trialEnd), scheduler: scheduler)()

        let expected = try #require(TrialReminderPolicy.reminderDate(
            trialEndsAt: trialEnd,
            now: now,
            calendar: calendar
        ))
        #expect(await scheduler.scheduled == [expected])
    }

    @Test("Outside a trial, schedules nothing", arguments: [SubscriptionStatus.notSubscribed, .expired])
    func nothingOutsideTrial(status: SubscriptionStatus) async throws {
        let scheduler = RecordingScheduler()

        try await makeUseCase(status: status, scheduler: scheduler)()

        #expect(await scheduler.scheduled.isEmpty)
    }

    private func makeUseCase(status: SubscriptionStatus, scheduler: RecordingScheduler) -> ScheduleTrialReminder {
        ScheduleTrialReminder(
            subscriptions: StubSubscriptions(status: status), scheduler: scheduler, calendar: calendar,
            now: { [now] in now }
        )
    }
}

private struct StubError: Error {}

private struct StubProfiles: UserProfileRepository {
    let hasProfile: Bool

    func currentProfile() async throws -> UserProfile? {
        hasProfile ? UserProfile(
            id: UUID(), sex: .female, birthDate: .distantPast, heightCm: 165, unitSystem: .metric, goal: .maintain,
            targetWeightKg: nil, weeklyPaceKg: nil, activityLevel: .sedentary, exerciseFrequency: .none,
            dietPreference: .standard, obstacles: [], createdAt: .distantPast, updatedAt: .distantPast
        ) : nil
    }

    func save(_: UserProfile) async throws {}
}

private actor StubSubscriptions: SubscriptionService {
    private let result: Result<SubscriptionStatus, Error>
    private(set) var statusRequests = 0

    init(status: SubscriptionStatus) {
        result = .success(status)
    }

    init(failing _: Bool) {
        result = .failure(StubError())
    }

    func status() async throws -> SubscriptionStatus {
        statusRequests += 1
        return try result.get()
    }

    func offers() async throws -> [SubscriptionOffer] {
        []
    }

    func purchase(_: SubscriptionOffer) async throws -> PurchaseOutcome {
        .cancelled
    }

    func restore() async throws -> SubscriptionStatus {
        try result.get()
    }
}

private struct StubSetupProgress: SetupProgressRepository {
    let completed: Bool

    func hasCompletedPermissionsSetup() async -> Bool {
        completed
    }

    func markPermissionsSetupCompleted() async {}
}

private actor RecordingScheduler: ReminderScheduler {
    private(set) var scheduled: [Date] = []

    func scheduleTrialEndReminder(at date: Date) async throws {
        scheduled.append(date)
    }
}
