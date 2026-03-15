import CoreGraphics
import Foundation
import SwiftData

@Model
final class PersistentMealRecord {
    @Attribute(.unique) var id: UUID
    var categoryRawValue: String
    var recordedAt: Date
    var title: String
    var calories: Int

    @Relationship(deleteRule: .cascade, inverse: \PersistentMealMacro.meal)
    var macros: [PersistentMealMacro]

    @Relationship(deleteRule: .cascade, inverse: \PersistentMealIngredient.meal)
    var ingredients: [PersistentMealIngredient]

    init(
        id: UUID,
        categoryRawValue: String,
        recordedAt: Date,
        title: String,
        calories: Int,
        macros: [PersistentMealMacro] = [],
        ingredients: [PersistentMealIngredient] = []
    ) {
        self.id = id
        self.categoryRawValue = categoryRawValue
        self.recordedAt = recordedAt
        self.title = title
        self.calories = calories
        self.macros = macros
        self.ingredients = ingredients
    }
}

@Model
final class PersistentMealMacro {
    @Attribute(.unique) var id: UUID
    var kindRawValue: String
    var grams: Int
    var sortOrder: Int
    var meal: PersistentMealRecord?

    init(
        id: UUID,
        kindRawValue: String,
        grams: Int,
        sortOrder: Int,
        meal: PersistentMealRecord? = nil
    ) {
        self.id = id
        self.kindRawValue = kindRawValue
        self.grams = grams
        self.sortOrder = sortOrder
        self.meal = meal
    }
}

@Model
final class PersistentMealIngredient {
    @Attribute(.unique) var id: UUID
    var name: String
    var emoji: String
    var sortOrder: Int
    var meal: PersistentMealRecord?

    init(
        id: UUID,
        name: String,
        emoji: String,
        sortOrder: Int,
        meal: PersistentMealRecord? = nil
    ) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.sortOrder = sortOrder
        self.meal = meal
    }
}

extension PersistentMealRecord {
    convenience init(domainModel meal: MealRecord) {
        self.init(
            id: meal.id,
            categoryRawValue: meal.category.rawValue,
            recordedAt: meal.recordedAt,
            title: meal.title,
            calories: meal.calories
        )

        macros = meal.macros.enumerated().map { index, macro in
            PersistentMealMacro(
                id: macro.id,
                kindRawValue: macro.kind.rawValue,
                grams: macro.grams,
                sortOrder: index,
                meal: self
            )
        }

        ingredients = meal.ingredients.enumerated().map { index, ingredient in
            PersistentMealIngredient(
                id: ingredient.id,
                name: ingredient.name,
                emoji: ingredient.emoji,
                sortOrder: index,
                meal: self
            )
        }
    }

    var domainModel: MealRecord {
        let orderedMacros = macros.sorted { $0.sortOrder < $1.sortOrder }
        let totalGrams = max(orderedMacros.reduce(0) { $0 + $1.grams }, 1)

        return MealRecord(
            id: id,
            category: MealCategory(rawValue: categoryRawValue) ?? .snack,
            recordedAt: recordedAt,
            title: title,
            calories: calories,
            macros: orderedMacros.map { macro in
                MealMacro(
                    id: macro.id,
                    kind: MacroKind(rawValue: macro.kindRawValue) ?? .carbs,
                    grams: macro.grams,
                    share: CGFloat(macro.grams) / CGFloat(totalGrams)
                )
            },
            ingredients: ingredients
                .sorted { $0.sortOrder < $1.sortOrder }
                .map { ingredient in
                    MealIngredient(
                        id: ingredient.id,
                        name: ingredient.name,
                        emoji: ingredient.emoji
                    )
                }
        )
    }
}
