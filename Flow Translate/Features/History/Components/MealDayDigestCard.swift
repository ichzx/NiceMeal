import SwiftUI

struct MealDayDigestCard: View {
    let log: MealDayLog
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NiceMealCardSurface {
            VStack(alignment: .leading, spacing: 14) {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 12) {
                        summaryHeader
                        calorieSummary(alignment: .leading)
                    }
                } else {
                    HStack(alignment: .top) {
                        summaryHeader

                        Spacer(minLength: 0)

                        calorieSummary(alignment: .trailing)
                    }
                }

                Text(metadataSummary)
                    .font(NiceMealTypography.mealMeta)
                    .foregroundStyle(.secondary)

                if !ingredientSummary.isEmpty {
                    Text(ingredientSummary)
                        .font(NiceMealTypography.chipLabel)
                        .foregroundStyle(.secondary)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 2)
                }
            }
            .padding(18)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityHint("Opens this day")
    }

    private var summaryHeader: some View {
        Text(log.date.formatted(.dateTime.month(.wide).day().weekday(.wide)))
            .font(.headline.weight(.semibold))
            .lineLimit(2)
    }

    private var metadataSummary: String {
        "\(log.mealCount) meals · \(log.ingredientCount) ingredients · \(log.mealWindowText)"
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

    private func calorieSummary(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text("\(log.totalCalories)")
                .font(NiceMealTypography.supportingMetric)
                .monospacedDigit()

            Text("kcal")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var accessibilitySummary: String {
        "\(log.date.formatted(.dateTime.month(.wide).day().weekday(.wide))), \(log.mealCount) meals, \(log.ingredientCount) ingredients, \(log.totalCalories) kilocalories"
    }
}
