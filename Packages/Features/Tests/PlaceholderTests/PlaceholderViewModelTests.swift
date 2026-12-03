import Domain
import Foundation
@testable import Placeholder
import Testing

@MainActor
@Suite("PlaceholderViewModel")
struct PlaceholderViewModelTests {
    private let today = Date(timeIntervalSince1970: 1_796_000_000)

    @Test("Starts in the loading state")
    func startsLoading() {
        let viewModel = PlaceholderViewModel(targetsRepository: StubDailyTargetsRepository(result: .success(nil)))

        #expect(viewModel.state == .loading)
    }

    @Test("Shows that no plan exists when there are no targets")
    func noPlanWhenNoTargets() async {
        let viewModel = PlaceholderViewModel(targetsRepository: StubDailyTargetsRepository(result: .success(nil)))

        await viewModel.load()

        #expect(viewModel.state == .noPlan)
    }

    @Test("Shows today's targets when a plan exists")
    func planReadyWithTargets() async {
        let targets = makeTargets()
        let viewModel = PlaceholderViewModel(
            targetsRepository: StubDailyTargetsRepository(result: .success(targets))
        )

        await viewModel.load()

        #expect(viewModel.state == .planReady(targets))
    }

    @Test("Asks for the targets effective today")
    func requestsTodaysTargets() async {
        let repository = StubDailyTargetsRepository(result: .success(nil))
        let viewModel = PlaceholderViewModel(targetsRepository: repository, now: { [today] in today })

        await viewModel.load()

        #expect(await repository.requestedDates == [today])
    }

    @Test("Shows a failure when the targets cannot be read")
    func failureWhenRepositoryThrows() async {
        let viewModel = PlaceholderViewModel(
            targetsRepository: StubDailyTargetsRepository(result: .failure(StubError()))
        )

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    private func makeTargets() -> DailyTargets {
        DailyTargets(
            id: UUID(),
            effectiveFrom: today,
            calories: 1850,
            proteinG: 140,
            carbsG: 185,
            fatG: 60,
            waterMl: 2500,
            isManualOverride: false
        )
    }
}

private struct StubError: Error {}

private actor StubDailyTargetsRepository: DailyTargetsRepository {
    private let result: Result<DailyTargets?, Error>
    private(set) var requestedDates: [Date] = []

    init(result: Result<DailyTargets?, Error>) {
        self.result = result
    }

    func targets(effectiveOn date: Date) async throws -> DailyTargets? {
        requestedDates.append(date)
        return try result.get()
    }

    func save(_: DailyTargets) async throws {}
}
