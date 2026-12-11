import DesignSystem
import Domain
import SwiftUI

/// Analysis §5.1 screen 17, §16 (design 06): the personal plan and the medical disclaimer.
struct PlanResultScreen: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                if let plan = viewModel.plan {
                    content(plan)
                        .padding(.bottom, Spacing.xl)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            Button { Task { await viewModel.confirm(.planResult) } } label: {
                if viewModel.state == .saving {
                    ProgressView().tint(AppColor.onAccent.color)
                } else {
                    Text("onboarding.continue", bundle: .module)
                }
            }
            .buttonStyle(.primary)
            .disabled(viewModel.plan == nil || viewModel.state == .saving)
            Text("onboarding.plan.disclaimer", bundle: .module)
                .typography(.caption, weight: .regular)
                .foregroundStyle(AppColor.textSecondary.color)
                .multilineTextAlignment(.center)
                .padding(.vertical, Spacing.xs)
        }
        .padding(.horizontal, Spacing.onboardingScreenMargin)
        .background(AppColor.background.color.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
    }

    private func content(_ plan: PersonalPlan) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("onboarding.plan.title", bundle: .module)
                .typography(.title)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, Spacing.m)
            Text("onboarding.plan.subtitle", bundle: .module)
                .typography(.callout, weight: .regular)
                .foregroundStyle(AppColor.textSecondary.color)
                .padding(.bottom, Spacing.xs)
            calorieCard(plan)
            HStack(spacing: Spacing.xs) {
                macroCard(
                    Text("onboarding.plan.protein", bundle: .module),
                    grams: plan.macros.proteinG,
                    kcalPerGram: 4,
                    calories: plan.calories,
                    color: .protein
                )
                macroCard(
                    Text("onboarding.plan.carbs", bundle: .module),
                    grams: plan.macros.carbsG,
                    kcalPerGram: 4,
                    calories: plan.calories,
                    color: .carbs
                )
                macroCard(
                    Text("onboarding.plan.fat", bundle: .module),
                    grams: plan.macros.fatG,
                    kcalPerGram: 9,
                    calories: plan.calories,
                    color: .fat
                )
            }
            waterCard(plan)
            if let target = viewModel.answers.targetWeightKg, let current = viewModel.answers.currentWeightKg {
                goalCard(currentKg: current, targetKg: target, date: plan.estimatedGoalDate)
            }
        }
        .foregroundStyle(AppColor.textPrimary.color)
    }

    private func calorieCard(_ plan: PersonalPlan) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text("onboarding.plan.calories", bundle: .module)
                .typography(.subheadline, weight: .semibold)
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text(verbatim: PlanText.calories(plan.calories, locale: locale)).typography(.numericL)
                Text("onboarding.unit.kcal", bundle: .module).typography(.title2)
            }
        }
        .foregroundStyle(AppColor.onAccent.color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.l)
        .background(AppColor.accent.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// The ring shows the macro's share of the day's calories, as on the design.
    private func macroCard(
        _ name: Text, grams: Int, kcalPerGram: Int, calories: Int, color: AppColor
    ) -> some View {
        let share = calories > 0 ? Double(grams * kcalPerGram) / Double(calories) : 0
        return VStack(spacing: Spacing.xxs) {
            RingProgress(fraction: share, color: color, lineWidth: Layout.macroRingLineWidth)
                .frame(width: Layout.macroRingDiameter, height: Layout.macroRingDiameter)
                .overlay {
                    Text(verbatim: PlanText.percent(share, locale: locale))
                        .typography(.footnote, weight: .bold)
                        .foregroundStyle(AppColor.textSecondary.color)
                }
            Text("onboarding.plan.grams \(grams)", bundle: .module).typography(.title2)
            name.typography(.footnote).foregroundStyle(AppColor.textSecondary.color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.m)
        .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.smallCard, style: .continuous))
        .cardElevation(cornerRadius: Radius.smallCard)
        .accessibilityElement(children: .combine)
    }

    private func waterCard(_ plan: PersonalPlan) -> some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: "drop.fill")
                .foregroundStyle(AppColor.water.color)
                .frame(width: Layout.minTouchTarget, height: Layout.minTouchTarget)
                .background(AppColor.waterSoft.color, in: RoundedRectangle(cornerRadius: Radius.small))
                .accessibilityHidden(true)
            Text("onboarding.plan.water", bundle: .module)
                .typography(.callout)
                .foregroundStyle(AppColor.textSecondary.color)
            Spacer()
            Text(verbatim: PlanText.liters(fromMilliliters: plan.waterMl, locale: locale))
                .typography(.title2)
                .foregroundStyle(AppColor.water.color)
        }
        .padding(Spacing.m)
        .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.smallCard, style: .continuous))
        .cardElevation(cornerRadius: Radius.smallCard)
        .accessibilityElement(children: .combine)
    }

    private func goalCard(currentKg: Double, targetKg: Double, date: Date?) -> some View {
        let units = BodyUnits(viewModel.answers.unitSystem)
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(alignment: .firstTextBaseline) {
                Text("onboarding.plan.targetWeight", bundle: .module)
                    .typography(.callout)
                    .foregroundStyle(AppColor.textSecondary.color)
                Spacer()
                HStack(spacing: Spacing.xxs) {
                    Text(verbatim: units.weightWithUnit(currentKg, locale: locale))
                    Image(systemName: "arrow.right").accessibilityHidden(true)
                    Text(verbatim: units.weightWithUnit(targetKg, locale: locale))
                        .foregroundStyle(AppColor.accent.color)
                }
                .typography(.headline)
            }
            ProgressBar(fraction: 1)
            HStack {
                Text("onboarding.plan.today", bundle: .module)
                Spacer()
                if let date {
                    Text(verbatim: PlanText.date(date, locale: locale))
                }
            }
            .typography(.caption)
            .foregroundStyle(AppColor.textSecondary.color)
        }
        .padding(Spacing.m)
        .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.smallCard, style: .continuous))
        .cardElevation(cornerRadius: Radius.smallCard)
        .accessibilityElement(children: .combine)
    }
}
