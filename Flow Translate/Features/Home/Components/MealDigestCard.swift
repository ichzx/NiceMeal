import SwiftUI

struct MealDigestCard: View {
    let meal: MealRecord
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NiceMealCardSurface {
            VStack(alignment: .leading, spacing: 16) {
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

                ingredientSection
                    .accessibilityHidden(true)
            }
            .padding(20)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityHint("Opens meal details")
    }

    private var ingredientSection: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], spacing: 8) {
                    ForEach(meal.ingredients) { ingredient in
                        NiceMealIngredientChip(ingredient: ingredient)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(meal.ingredients) { ingredient in
                            NiceMealIngredientChip(ingredient: ingredient)
                        }
                    }
                }
            }
        }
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

    private func calorieBlock(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text("\(meal.calories)")
                .font(.title3.weight(.bold))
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
