import DesignSystem
import Domain
import SwiftUI

/// The whole onboarding, from the welcome screen to the plan result (analysis §5).
public struct OnboardingFlowView: View {
    @State private var viewModel: OnboardingViewModel
    private let appName: String

    public init(viewModel: OnboardingViewModel, appName: String) {
        _viewModel = State(initialValue: viewModel)
        self.appName = appName
    }

    public var body: some View {
        NavigationStack(path: $viewModel.path) {
            WelcomeScreen(appName: appName) { Task { await viewModel.confirm(.welcome) } }
                .navigationDestination(for: OnboardingScreen.self) { screen in
                    destination(screen)
                }
        }
        .tint(AppColor.accent.color)
        .opacity(viewModel.state == .loading ? 0 : 1)
        .sheet(item: $viewModel.sheet) { sheet in
            switch sheet {
            case .losingWeightNotAdvised:
                LosingWeightNotAdvisedSheet(viewModel: viewModel)
            case let .targetBelowHealthyBMI(suggested):
                UnhealthyTargetSheet(viewModel: viewModel, suggestedMinimumKg: suggested)
            }
        }
        .alert(
            Text("onboarding.saveFailed.title", bundle: .module),
            isPresented: Binding(get: { viewModel.state == .saveFailed }, set: { _ in })
        ) {
            Button { Task { await viewModel.finish() } } label: {
                Text("onboarding.saveFailed.retry", bundle: .module)
            }
        } message: {
            Text("onboarding.saveFailed.message", bundle: .module)
        }
        .task { await viewModel.start() }
    }

    @ViewBuilder
    private func destination(_ screen: OnboardingScreen) -> some View {
        switch screen {
        case .underage: UnderageScreen(viewModel: viewModel)
        case let .step(step): stepScreen(step)
        }
    }

    /// One case per step: the switch is long because the flow is, not because it branches on logic.
    @ViewBuilder
    // swiftlint:disable:next cyclomatic_complexity
    private func stepScreen(_ step: OnboardingStep) -> some View {
        switch step {
        case .welcome: WelcomeScreen(appName: appName) { Task { await viewModel.confirm(.welcome) } }
        case .goal: GoalScreen(viewModel: viewModel)
        case .sex: SexScreen(viewModel: viewModel)
        case .birthDate: BirthDateScreen(viewModel: viewModel)
        case .height: HeightScreen(viewModel: viewModel)
        case .currentWeight: CurrentWeightScreen(viewModel: viewModel)
        case .targetWeight: TargetWeightScreen(viewModel: viewModel)
        case .activity: ActivityScreen(viewModel: viewModel)
        case .pace: PaceScreen(viewModel: viewModel)
        case .exercise: ExerciseScreen(viewModel: viewModel)
        case .diet: DietScreen(viewModel: viewModel)
        case .obstacles: ObstaclesScreen(viewModel: viewModel)
        case .howItWorks: HowItWorksScreen(viewModel: viewModel)
        case .preparing: PreparingScreen(viewModel: viewModel)
        case .planResult: PlanResultScreen(viewModel: viewModel)
        }
    }
}
