import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 8, §6.3, §6.4 (design 04): pace with a live goal date and the calorie-floor warning.
struct PaceScreen: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        let goal = viewModel.answers.goal ?? .lose
        let options = GoalAdjustment.paceOptionsKg(for: goal)
        let pace = viewModel.answers.weeklyPaceKg ?? GoalAdjustment.defaultPaceKg(for: goal) ?? 0
        let units = BodyUnits(viewModel.answers.unitSystem)
        QuestionScreen(viewModel: viewModel, step: .pace, title: Text("onboarding.pace.title", bundle: .module)) {
            VStack(spacing: Spacing.l) {
                paceValue(goal: goal, pace: pace, units: units)
                slider(options: options, pace: pace, units: units)
                summary(goal: goal, pace: pace, units: units)
                warnings(goal: goal, options: options, pace: pace)
            }
        }
    }

    private func paceValue(goal: Goal, pace: Double, units: BodyUnits) -> some View {
        VStack(spacing: Spacing.xs) {
            (goal == .gain
                ? Text("onboarding.pace.label.gain", bundle: .module)
                : Text("onboarding.pace.label.lose", bundle: .module))
                .typography(.subheadline, weight: .semibold)
                .foregroundStyle(AppColor.textSecondary.color)
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text(verbatim: PlanText.pace(pace, units: units, locale: locale))
                    .typography(.numericL)
                    .contentTransition(.numericText())
                (units.system == .metric
                    ? Text("onboarding.pace.unit.kg", bundle: .module)
                    : Text("onboarding.pace.unit.lb", bundle: .module))
                    .typography(.title2)
                    .foregroundStyle(AppColor.textSecondary.color)
            }
            .foregroundStyle(AppColor.textPrimary.color)
            if pace == GoalAdjustment.defaultPaceKg(for: goal) {
                Badge(Text("onboarding.pace.recommended", bundle: .module))
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func slider(options: [Double], pace: Double, units: BodyUnits) -> some View {
        VStack(spacing: Spacing.xxs) {
            Slider(
                value: Binding(
                    get: { Double(options.firstIndex(of: pace) ?? 0) },
                    set: { viewModel.selectPace(options[Int($0.rounded())]) }
                ),
                in: 0 ... Double(max(options.count - 1, 1)),
                step: 1
            ) {
                Text("onboarding.pace.title", bundle: .module)
            }
            .tint(AppColor.accent.color)
            .accessibilityValue(Text(verbatim: PlanText.pace(pace, units: units, locale: locale)))
            HStack {
                ForEach(options, id: \.self) { option in
                    Text(verbatim: PlanText.pace(option, units: units, locale: locale))
                    if option != options.last {
                        Spacer()
                    }
                }
            }
            .typography(.footnote)
            .foregroundStyle(AppColor.textSecondary.color)
            HStack {
                Text("onboarding.pace.slowest", bundle: .module)
                Spacer()
                Text("onboarding.pace.fastest", bundle: .module)
            }
            .typography(.caption, weight: .regular)
            .foregroundStyle(AppColor.textSecondary.color)
        }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private func summary(goal: Goal, pace: Double, units: BodyUnits) -> some View {
        let current = viewModel.answers.currentWeightKg ?? 0
        let target = viewModel.answers.targetWeightKg ?? current
        let currentText = units.weightWithUnit(current, locale: locale)
        let targetText = units.weightWithUnit(target, locale: locale)
        let difference = PlanText.calories(viewModel.dailyEnergyDifferenceKcal(forPaceKg: pace) ?? 0, locale: locale)
        HStack(spacing: Spacing.m) {
            SelectionIconBox(background: .accentSoft) {
                Image(systemName: "calendar").font(.title3).foregroundStyle(AppColor.accent.color)
            }
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                if let date = viewModel.planPreview(forPaceKg: pace)?.estimatedGoalDate {
                    let dateText = Text(PlanText.date(date, locale: locale)).foregroundStyle(AppColor.accent.color)
                    Text("onboarding.pace.goalDate \(dateText)", bundle: .module)
                        .typography(.body, weight: .semibold)
                } else {
                    Text("onboarding.pace.noGoalDate", bundle: .module)
                        .typography(.body, weight: .semibold)
                }
                (goal == .gain
                    ? Text("onboarding.pace.detail.gain \(currentText) \(targetText) \(difference)", bundle: .module)
                    : Text("onboarding.pace.detail.lose \(currentText) \(targetText) \(difference)", bundle: .module))
                    .typography(.footnote, weight: .regular)
                    .foregroundStyle(AppColor.textSecondary.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(AppColor.textPrimary.color)
        .padding(Spacing.m)
        .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .cardElevation()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func warnings(goal: Goal, options: [Double], pace: Double) -> some View {
        if viewModel.planPreview(forPaceKg: pace)?.isCalorieFloorApplied == true {
            InfoCard(
                .warning,
                systemImage: "exclamationmark.circle",
                message: Text("onboarding.pace.floorWarning", bundle: .module)
            )
        } else if goal == .lose, pace == options.last {
            InfoCard(
                .warning,
                systemImage: "info.circle",
                message: Text("onboarding.pace.fastestWarning", bundle: .module)
            )
        }
    }
}
