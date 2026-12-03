import Navigation
import Placeholder
import SwiftUI

/// Hosts the main navigation stack. Add `.navigationDestination(for: Route.self)` with the first `Route` case.
struct AppRootView: View {
    let container: AppContainer
    @State private var router = AppRouter()

    var body: some View {
        NavigationStack(path: $router.path) {
            PlaceholderView(viewModel: container.makePlaceholderViewModel())
        }
    }
}
