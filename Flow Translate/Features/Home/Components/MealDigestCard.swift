import SwiftUI

struct MealDigestCard: View {
    let meal: MealRecord
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NiceMealCardSurface {
            VStack(alignment: .leading, spacing: 14) {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 12) {
                        titleBlock
                        calorieBlock(alignment: .leading)
                    }
                } else {
                    HStack(alignment: .top, spacing: 12) {
                        titleBlock

                        Spacer(minLength: 0)

                        calorieBlock(alignment: .trailing)
                    }
                }

                Group {
                    if dynamicTypeSize.isAccessibilitySize {
                        VStack(spacing: 12) {
                            ForEach(meal.macros) { macro in
                                NiceMealMacroMeter(macro: macro)
                            }
                        }
                    } else {
                        HStack(spacing: 12) {
                            ForEach(meal.macros) { macro in
                                NiceMealMacroMeter(macro: macro)
                            }
                        }
                    }
                }

                if !ingredientsSummary.isEmpty {
                    Text(ingredientsSummary)
                        .font(NiceMealTypography.chipLabel)
                        .foregroundStyle(.secondary)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 2)
                }
            }
            .padding(20)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityHint("Opens meal details")
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meal.title)
                .font(NiceMealTypography.mealTitle)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 2)

            Text("\(meal.category.title) • \(meal.recordedAt.formatted(.dateTime.hour().minute()))")
                .font(NiceMealTypography.mealMeta)
                .foregroundStyle(.secondary)
        }
    }

    private var ingredientsSummary: String {
        let names = meal.ingredients.prefix(3).map(\.name)
        guard !names.isEmpty else {
            return ""
        }

        let overflow = meal.ingredients.count - names.count
        let suffix = overflow > 0 ? " +\(overflow) more" : ""
        return names.joined(separator: " · ") + suffix
    }

    private func calorieBlock(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text("\(meal.calories)")
                .font(NiceMealTypography.supportingMetric)
                .monospacedDigit()

            Text("kcal")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var accessibilitySummary: String {
        "\(meal.title), \(meal.category.title), \(meal.recordedAt.formatted(.dateTime.hour().minute())), \(meal.calories) kilocalories"
    }
}
