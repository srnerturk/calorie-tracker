/// Asks for Apple Health access to the data in analysis §15. Denial never blocks a flow (§19).
public protocol HealthAuthorizationService: Sendable {
    /// `false` on devices without Apple Health; the permission screen is then skipped.
    var isAvailable: Bool { get }
    /// Shows the system sheet. Apple Health does not reveal what was granted for reading.
    func requestAuthorization() async
}
