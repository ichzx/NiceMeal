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

                Group {
                    if dynamicTypeSize.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: 8) {
                            summaryPill(title: "Meals", value: "\(log.mealCount)")
                            summaryPill(title: "Ingredients", value: "\(log.ingredientCount)")
                        }
                    } else {
                        HStack(spacing: 10) {
                            summaryPill(title: "Meals", value: "\(log.mealCount)")
                            summaryPill(title: "Ingredients", value: "\(log.ingredientCount)")
                        }
                    }
                }

                Group {
                    if dynamicTypeSize.isAccessibilitySize {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], spacing: 8) {
                            ForEach(log.featuredIngredients.prefix(5)) { ingredient in
                                NiceMealIngredientChip(ingredient: ingredient)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(log.featuredIngredients.prefix(5)) { ingredient in
                                    NiceMealIngredientChip(ingredient: ingredient)
                                }
                            }
                        }
                    }
                }
                .accessibilityHidden(true)
            }
            .padding(18)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityHint("Opens this day")
    }

    private func summaryPill(title: String, value: String) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.caption.weight(.semibold))
                .monospacedDigit()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            Capsule(style: .continuous)
                .fill(NiceMealColor.surfacePrimary)
        )
        .overlay(
            Capsule(style: .continuous)
                .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
        )
    }

    private var summaryHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(log.date.formatted(.dateTime.month(.wide).day().weekday(.wide)))
                .font(.headline.weight(.semibold))
                .lineLimit(2)

            Text(log.mealWindowText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func calorieSummary(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text("~\(log.totalCalories)")
                .font(.title3.weight(.bold))
                .monospacedDigit()

            Text("kcal")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var accessibilitySummary: String {
        "\(log.date.formatted(.dateTime.month(.wide).day().weekday(.wide))), \(log.mealCount) meals, \(log.ingredientCount) ingredients, approximately \(log.totalCalories) kilocalories"
    }
}
