import Domain
import UserNotifications

public struct UserNotificationPermissionService: NotificationPermissionService {
    public init() {}

    public func requestAuthorization() async -> Bool {
        // A failed request is treated as a refusal: denial never blocks a flow (analysis §19).
        await (try? UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }
}
