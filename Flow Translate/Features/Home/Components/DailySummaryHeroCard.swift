import SwiftUI

struct DailySummaryHeroCard: View {
    let log: MealDayLog
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NiceMealCardSurface(
            cornerRadius: NiceMealRadius.hero,
            fill: NiceMealColor.elevated,
            shadowOpacity: 0.04
        ) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 18) {
                        calorieHeader

                        IngredientHaloView(
                            mainIngredient: log.primaryIngredient,
                            surroundingIngredients: log.surroundingIngredients,
                            overflowCount: log.overflowIngredientCount
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 132)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(accessibilityIngredientSummary)

                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(log.summaryMacros) { macro in
                                NiceMealMacroMeter(macro: macro)
                            }
                        }
                    }
                } else {
                    VStack(alignment: .leading, spacing: 16) {
                        calorieHeader

                        HStack(alignment: .center, spacing: 16) {
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(log.summaryMacros) { macro in
                                    NiceMealMacroMeter(macro: macro)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                            .layoutPriority(1)

                            IngredientHaloView(
                                mainIngredient: log.primaryIngredient,
                                surroundingIngredients: log.surroundingIngredients,
                                overflowCount: log.overflowIngredientCount
                            )
                            .frame(width: 116, height: 116)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(accessibilityIngredientSummary)
                        }
                    }
                }
            }
            .padding(18)
        }
        .accessibilityElement(children: .contain)
    }

    private var accessibilityIngredientSummary: String {
        let names = log.featuredIngredients.prefix(5).map(\.name).joined(separator: ", ")
        if names.isEmpty {
            return "No ingredients recorded"
        }
        return "Top ingredients: \(names)"
    }

    private var calorieHeader: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("~\(log.totalCalories)")
                .font(NiceMealTypography.heroMetric)
                .monospacedDigit()

            Text("kcal")
                .font(.headline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Estimated calories")
        .accessibilityValue("\(log.totalCalories) kilocalories")
    }
}
