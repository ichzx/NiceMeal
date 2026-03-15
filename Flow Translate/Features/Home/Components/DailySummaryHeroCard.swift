import SwiftUI

struct DailySummaryHeroCard: View {
    let log: MealDayLog

    var body: some View {
        NiceMealCardSurface(
            cornerRadius: NiceMealRadius.hero,
            fill: NiceMealColor.elevated
        ) {
            VStack(alignment: .leading, spacing: 18) {
                calorieHeader

                Text(daySummary)
                    .font(NiceMealTypography.mealMeta)
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(log.summaryMacros) { macro in
                        NiceMealMacroMeter(macro: macro)
                    }
                }

                if !ingredientSummary.isEmpty {
                    Text(ingredientSummary)
                        .font(NiceMealTypography.chipLabel)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            .padding(18)
        }
        .accessibilityElement(children: .contain)
    }

    private var daySummary: String {
        "\(log.mealCount) meals logged · \(log.ingredientCount) ingredients"
    }

    private var ingredientSummary: String {
        let names = log.featuredIngredients.prefix(3).map(\.name)
        guard !names.isEmpty else {
            return ""
        }

        let overflow = log.featuredIngredients.count - names.count
        let suffix = overflow > 0 ? " +\(overflow) more" : ""
        return names.joined(separator: " · ") + suffix
    }

    private var calorieHeader: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(log.totalCalories)")
                .font(NiceMealTypography.heroMetric)
                .monospacedDigit()

            Text("kcal")
                .font(NiceMealTypography.supportingMetric)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Total calories")
        .accessibilityValue("\(log.totalCalories) kilocalories")
    }
}
