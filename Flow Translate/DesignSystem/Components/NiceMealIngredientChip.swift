import SwiftUI

struct NiceMealIngredientChip: View {
    let ingredient: MealIngredient
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 6) {
            Text(ingredient.emoji)
                .font(.subheadline)
                .accessibilityHidden(true)

            Text(ingredient.name)
                .font(NiceMealTypography.chipLabel)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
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
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ingredient.name)
    }
}
