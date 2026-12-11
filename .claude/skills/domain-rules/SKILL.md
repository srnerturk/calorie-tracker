---
name: domain-rules
description: Where the business analysis's calculations and safety rules (BMR/TDEE, macros, water, minimum calorie floor, BMI checks, 18+ age limit, pace limits, meal-time assignment) live in Domain and how each is tested. Use before implementing or changing any calculation, threshold, or validation rule.
---

# domain-rules

The rules themselves live only in `docs/kalori-takip-mvp-is-analizi.md`; this skill tells you where they go. **Always read the cited section; never copy numbers from memory or from this file.**

## Where each rule lives

| Rule | Analysis | Location in `Packages/Domain/Sources/Domain/` |
|---|---|---|
| BMR (Mifflin-St Jeor), TDEE, activity multipliers | §6.1, §6.2, §5.2 | `Plan/EnergyCalculator.swift` |
| Pace options/defaults, daily deficit/surplus, goal date, target direction | §6.3 | `Plan/GoalAdjustment.swift` |
| Minimum calorie floor (also for manual edits) | §6.4, §12, §19 | `Safety/MinimumCalorieFloor.swift` |
| Macro split and rounding | §6.5 | `Plan/MacroSplit.swift` |
| Water target | §6.6 | `Plan/WaterTarget.swift` |
| Whole plan (10 kcal rounding, floor → slower effective pace and later date) | §6 | `Plan/PlanCalculator.swift` (`PlanInput` → `PersonalPlan`) |
| BMI, healthy weight range (24.9 upper bound is display only) | §5.3 | `Safety/BodyMassIndex.swift` |
| Age under 18, target BMI, current BMI vs "lose" | §5.3 | `Safety/OnboardingSafetyRules.swift` |
| Height/weight input ranges | §5.1 | `Safety/BodyMeasurementLimits.swift` |
| Onboarding order, skipped screens, required answers, where safety rules stop the flow | §5.1, §5.3 | `Onboarding/OnboardingFlow.swift`. Activity comes **before** pace (the pace screen needs TDEE for the §6.4 floor; product decision 2026-12-11) |
| Finishing onboarding (weight, targets, then profile last) | §5, §13 | `UseCases/CompleteOnboarding.swift` |
| What the app opens: onboarding, paywall, one-time permission setup, full, read-only (unknown subscription → read-only, never locked out) | §5.1 notes, §11.2 | `Access/AccessPolicy.swift`; `UseCases/ResolveAppAccess.swift` |
| Subscription status and access; offers, yearly preselected, price per month | §11 | `Subscription/SubscriptionStatus.swift`, `Subscription/SubscriptionOffer.swift` |
| Trial timeline on the paywall (reminder day = trial − 2) | §11.1 | `Subscription/PaywallTimeline.swift` |
| Trial-end reminder: 10:00 two days before the end, none if past | §10 | `Subscription/TrialReminderPolicy.swift`; `UseCases/ScheduleTrialReminder.swift` |
| Analytics event names and properties (no health values) | §17 | `Analytics/AnalyticsEvent.swift`, tested as a contract |
| Plan recalculation, 2 kg prompt | §6.7 | `Plan/PlanRecalculationPolicy.swift` |
| Default meal by time of day | §7.2 | `Meals/MealTypeResolver.swift` |
| Proportional portion scaling | §8.2 | `Meals/PortionScaler.swift` |
| Entity-derived totals | §13 | on the entity (`FoodEntry.totalNutrition`) |

Files that do not exist yet are created by the feature that first needs them. Keep this table up to date.

## How to write one

- Pure Swift `struct` or `enum` with static or instance functions. Inputs and outputs are Domain types. No `Date()` or `Calendar.current` inside: inject `now` / `calendar` so tests stay deterministic.
- Each threshold is a named constant next to its rule, with a `// Analysis §x.y` comment. The analysis says the thresholds await dietitian review, so keep them in one place.
- A rule violation is returned as a value (e.g. `enum TargetWeightCheck { case ok, belowHealthyBMI(suggestedMinimumKg:) }`), not thrown and not a UI string.

## How to test

- `Packages/Domain/Tests/DomainTests/<RuleName>Tests.swift`, using Swift Testing. Write the test first.
- Cover a worked example from the analysis, **each boundary** (exactly 18, 17 years 364 days; BMI exactly 18.5; the floor reached exactly), and rounding (10 kcal, 5 g, 250 ml).
- Use `@Test(arguments:)` for tables such as activity multipliers, macro splits and meal-time ranges.
- Run quickly with `cd Packages/Domain && swift test`.
