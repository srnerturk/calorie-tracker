import SwiftUI

@main
struct CalorieTrackerApp: App {
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            AppRootView(container: container)
        }
    }
}
