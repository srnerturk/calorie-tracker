import Launch
import SwiftUI

@main
struct CalorieTrackerApp: App {
    private let container = Result { try AppContainer() }

    var body: some Scene {
        WindowGroup {
            switch container {
            case let .success(container): AppRootView(container: container)
            case .failure: LaunchFailureView()
            }
        }
    }
}
