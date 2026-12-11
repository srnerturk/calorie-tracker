/// Asks for permission to send local notifications.
public protocol NotificationPermissionService: Sendable {
    /// Shows the system prompt the first time; returns whether notifications are allowed.
    func requestAuthorization() async -> Bool
}
