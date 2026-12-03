import Domain
import Foundation
import Observation

/// Temporary launch screen state: whether a plan exists today. Replaced when onboarding lands.
@MainActor
@Observable
public final class PlaceholderViewModel {
    public enum State: Equatable {
        case loading
        case noPlan
        case planReady(DailyTargets)
        case failed
    }

    public private(set) var state: State = .loading

    private let targetsRepository: DailyTargetsRepository
    private let now: @Sendable () -> Date

    public init(targetsRepository: DailyTargetsRepository, now: @escaping @Sendable () -> Date = Date.init) {
        self.targetsRepository = targetsRepository
        self.now = now
    }

    public func load() async {
        do {
            if let targets = try await targetsRepository.targets(effectiveOn: now()) {
                state = .planReady(targets)
            } else {
                state = .noPlan
            }
        } catch {
            state = .failed
        }
    }
}
