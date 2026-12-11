import Domain
import Observation

/// Decides what the app shows: onboarding, the paywall, the one-time permission setup, or the app.
@MainActor
@Observable
public final class LaunchViewModel {
    public enum State: Equatable, Sendable {
        case loading
        case onboarding
        case paywall
        case permissionsSetup
        /// Read-only when the subscription has expired or could not be read (analysis §11.2).
        case app(isReadOnly: Bool)
        /// The stored profile could not be read; restarting onboarding would hide the user's data.
        case failed
    }

    public private(set) var state: State = .loading

    private let resolveAccess: @Sendable () async throws -> AppAccess

    /// - Parameter resolveAccess: usually a ``ResolveAppAccess`` use case.
    public init(resolveAccess: @escaping @Sendable () async throws -> AppAccess) {
        self.resolveAccess = resolveAccess
    }

    public func load() async {
        do {
            state = switch try await resolveAccess() {
            case .onboarding: .onboarding
            case .paywall: .paywall
            case .permissionsSetup: .permissionsSetup
            case .full: .app(isReadOnly: false)
            case .readOnly: .app(isReadOnly: true)
            }
        } catch {
            state = .failed
        }
    }

    /// Onboarding, a purchase or the permission setup finished: decide again what comes next.
    public func stepFinished() async {
        await load()
    }
}
