import Domain
import Foundation
@testable import Launch
import Testing

@MainActor
@Suite("LaunchViewModel")
struct LaunchViewModelTests {
    @Test("Starts by loading")
    func startsLoading() {
        #expect(makeViewModel(access: .success(.onboarding)).state == .loading)
    }

    @Test(
        "Opens what the access policy decides",
        arguments: [
            (AppAccess.onboarding, LaunchViewModel.State.onboarding),
            (.paywall, .paywall),
            (.permissionsSetup, .permissionsSetup),
            (.full, .app(isReadOnly: false)),
            (.readOnly, .app(isReadOnly: true)),
        ]
    )
    func followsAccess(access: AppAccess, state: LaunchViewModel.State) async {
        let viewModel = makeViewModel(access: .success(access))

        await viewModel.load()

        #expect(viewModel.state == state)
    }

    @Test("A profile that cannot be read shows a failure instead of restarting onboarding")
    func failure() async {
        let viewModel = makeViewModel(access: .failure(StubError()))

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test("Finishing a step re-evaluates access, e.g. onboarding → paywall → setup → app")
    func refreshAfterStep() async {
        let access = AccessSequence([.onboarding, .paywall])
        let viewModel = LaunchViewModel(resolveAccess: { try await access.next() })
        await viewModel.load()

        await viewModel.stepFinished()

        #expect(viewModel.state == .paywall)
    }

    private func makeViewModel(access: Result<AppAccess, Error>) -> LaunchViewModel {
        LaunchViewModel(resolveAccess: { try access.get() })
    }
}

private struct StubError: Error {}

private actor AccessSequence {
    private var remaining: [AppAccess]

    init(_ sequence: [AppAccess]) {
        remaining = sequence
    }

    func next() throws -> AppAccess {
        remaining.removeFirst()
    }
}
