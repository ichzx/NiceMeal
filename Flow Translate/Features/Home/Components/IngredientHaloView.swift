import SwiftUI

struct IngredientHaloView: View {
    let mainIngredient: MealIngredient?
    let surroundingIngredients: [MealIngredient]
    let overflowCount: Int

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(NiceMealColor.surfacePrimary)
                    .accessibilityHidden(true)

                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                    .accessibilityHidden(true)

                Circle()
                    .fill(NiceMealColor.elevated.opacity(0.96))
                    .frame(width: 78, height: 78)
                    .position(x: proxy.size.width * 0.54, y: proxy.size.height * 0.54)
                    .accessibilityHidden(true)

                if let mainIngredient {
                    IngredientOrb(
                        ingredient: mainIngredient,
                        diameter: 62,
                        rotation: 0
                    )
                    .position(x: proxy.size.width * 0.54, y: proxy.size.height * 0.54)
                }

                ForEach(Array(surroundingIngredients.enumerated()), id: \.element.id) { index, ingredient in
                    let placement = surroundingPlacement(for: index, in: proxy.size)

                    IngredientOrb(
                        ingredient: ingredient,
                        diameter: placement.diameter,
                        rotation: placement.rotation
                    )
                    .position(x: placement.point.x, y: placement.point.y)
                }

                if overflowCount > 0 {
                    Text("+\(overflowCount)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(
                            Capsule(style: .continuous)
                                .fill(NiceMealColor.elevated)
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                        )
                        .position(x: proxy.size.width * 0.78, y: proxy.size.height * 0.84)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    private func surroundingPlacement(
        for index: Int,
        in size: CGSize
    ) -> (point: CGPoint, diameter: CGFloat, rotation: Double) {
        switch index {
        case 0:
            return (CGPoint(x: size.width * 0.30, y: size.height * 0.28), 42, -8)
        case 1:
            return (CGPoint(x: size.width * 0.76, y: size.height * 0.24), 46, 7)
        case 2:
            return (CGPoint(x: size.width * 0.26, y: size.height * 0.72), 40, 6)
        default:
            return (CGPoint(x: size.width * 0.76, y: size.height * 0.68), 38, -6)
        }
    }
}

private struct IngredientOrb: View {
    let ingredient: MealIngredient
    let diameter: CGFloat
    let rotation: Double

    var body: some View {
        ZStack {
            Circle()
                .fill(NiceMealColor.surfacePrimary)
                .overlay(
                    Circle()
                        .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                )
                .frame(width: diameter, height: diameter)

            Text(ingredient.emoji)
                .font(.system(size: diameter * 0.42))
                .accessibilityHidden(true)
        }
        .rotationEffect(.degrees(rotation))
        .accessibilityHidden(true)
    }
}
