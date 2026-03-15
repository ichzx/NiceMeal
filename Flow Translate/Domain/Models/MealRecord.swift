import Foundation

struct MealRecord: Identifiable, Hashable {
    let id: UUID
    let category: MealCategory
    let recordedAt: Date
    let title: String
    let calories: Int
    let macros: [MealMacro]
    let ingredients: [MealIngredient]

    init(
        id: UUID = UUID(),
        category: MealCategory,
        recordedAt: Date,
        title: String,
        calories: Int,
        macros: [MealMacro],
        ingredients: [MealIngredient]
    ) {
        self.id = id
        self.category = category
        self.recordedAt = recordedAt
        self.title = title
        self.calories = calories
        self.macros = macros
        self.ingredients = ingredients
    }
}
