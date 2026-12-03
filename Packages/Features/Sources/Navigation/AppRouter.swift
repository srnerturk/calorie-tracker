import Observation

/// Every screen that can be pushed onto the main navigation stack. Add a case per destination.
public enum Route: Hashable, Sendable {}

/// Owns the navigation path bound to the app's `NavigationStack`.
@MainActor
@Observable
public final class AppRouter {
    public var path: [Route] = []

    public init() {}
}
