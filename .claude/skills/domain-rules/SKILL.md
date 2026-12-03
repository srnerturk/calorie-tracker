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
| Daily deficit/surplus from pace; target date | §6.3 | `Plan/GoalAdjustment.swift` |
| Minimum calorie floor (also for manual edits) | §6.4, §12, §19 | `Safety/MinimumCalorieFloor.swift` |
| Macro split and rounding | §6.5 | `Plan/MacroSplit.swift` |
| Water target | §6.6 | `Plan/WaterTarget.swift` |
| Age under 18, target BMI, current BMI vs "lose" | §5.3 | `Safety/OnboardingSafetyRules.swift` |
| Height/weight input ranges | §5.1 | `Safety/BodyMeasurementLimits.swift` |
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
