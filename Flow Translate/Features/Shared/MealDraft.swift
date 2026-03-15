import SwiftUI

struct MealDraft: Hashable {
    var id: UUID
    var category: MealCategory
    var recordedAt: Date
    var title: String
    var calories: Int
    var carbs: Int
    var fat: Int
    var protein: Int
    var ingredientsText: String

    init(
        id: UUID = UUID(),
        category: MealCategory,
        recordedAt: Date,
        title: String,
        calories: Int,
        carbs: Int,
        fat: Int,
        protein: Int,
        ingredientsText: String
    ) {
        self.id = id
        self.category = category
        self.recordedAt = recordedAt
        self.title = title
        self.calories = calories
        self.carbs = carbs
        self.fat = fat
        self.protein = protein
        self.ingredientsText = ingredientsText
    }

    init(defaultDate: Date) {
        self.init(
            category: .breakfast,
            recordedAt: Self.defaultRecordedAt(for: defaultDate),
            title: "",
            calories: 420,
            carbs: 40,
            fat: 16,
            protein: 24,
            ingredientsText: ""
        )
    }

    init(meal: MealRecord) {
        self.init(
            id: meal.id,
            category: meal.category,
            recordedAt: meal.recordedAt,
            title: meal.title,
            calories: meal.calories,
            carbs: Self.grams(for: .carbs, in: meal),
            fat: Self.grams(for: .fat, in: meal),
            protein: Self.grams(for: .protein, in: meal),
            ingredientsText: meal.ingredients.map(\.name).joined(separator: ", ")
        )
    }

    init(recognitionResult: MealRecognitionResult, fallbackDate: Date = Date()) {
        let resolvedDate = recognitionResult.recordedAt ?? Self.defaultRecordedAt(for: fallbackDate)
        let resolvedIngredients = recognitionResult.ingredients
            .map(\.name)
            .joined(separator: ", ")

        self.init(
            category: recognitionResult.category ?? .lunch,
            recordedAt: resolvedDate,
            title: recognitionResult.title?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "Recognized Meal",
            calories: max(recognitionResult.nutrition.calories ?? 420, 1),
            carbs: max(recognitionResult.nutrition.carbs ?? 40, 0),
            fat: max(recognitionResult.nutrition.fat ?? 16, 0),
            protein: max(recognitionResult.nutrition.protein ?? 24, 0),
            ingredientsText: resolvedIngredients
        )
    }

    var mealRecord: MealRecord {
        let macroValues = [
            MealMacro(kind: .carbs, grams: carbs, share: macroShare(for: carbs)),
            MealMacro(kind: .fat, grams: fat, share: macroShare(for: fat)),
            MealMacro(kind: .protein, grams: protein, share: macroShare(for: protein))
        ]

        return MealRecord(
            id: id,
            category: category,
            recordedAt: recordedAt,
            title: trimmedTitle.nilIfEmpty ?? "Untitled Meal",
            calories: calories,
            macros: macroValues,
            ingredients: parsedIngredients.isEmpty ? [.init(name: "Meal", emoji: "🍽️")] : parsedIngredients
        )
    }

    var parsedIngredients: [MealIngredient] {
        ingredientsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { MealIngredient(name: $0, emoji: Self.emoji(for: $0)) }
    }

    var canSave: Bool {
        !trimmedTitle.isEmpty && calories > 0
    }

    var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func macroShare(for value: Int) -> CGFloat {
        let maxValue = max(carbs, fat, protein, 1)
        return CGFloat(value) / CGFloat(maxValue)
    }

    mutating func appendIngredientSuggestion(_ suggestion: String) {
        let current = ingredientsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !current.contains(suggestion) else { return }

        ingredientsText = (current + [suggestion]).joined(separator: ", ")
    }

    static let suggestedIngredients = ["Avocado", "Egg", "Rice", "Chicken", "Greens", "Yogurt"]

    private static func grams(for kind: MacroKind, in meal: MealRecord) -> Int {
        meal.macros.first(where: { $0.kind == kind })?.grams ?? 0
    }

    private static func defaultRecordedAt(for date: Date) -> Date {
        let calendar = Calendar.current
        let normalized = calendar.startOfDay(for: date)
        return calendar.date(bySettingHour: 12, minute: 0, second: 0, of: normalized) ?? normalized
    }

    private static func emoji(for ingredient: String) -> String {
        let lowered = ingredient.lowercased()

        switch lowered {
        case let value where value.contains("avocado"):
            return "🥑"
        case let value where value.contains("egg"):
            return "🍳"
        case let value where value.contains("rice"):
            return "🍚"
        case let value where value.contains("chicken"):
            return "🍗"
        case let value where value.contains("green") || value.contains("lettuce") || value.contains("salad"):
            return "🥬"
        case let value where value.contains("yogurt"):
            return "🥣"
        case let value where value.contains("salmon"):
            return "🍣"
        case let value where value.contains("bread") || value.contains("toast"):
            return "🍞"
        case let value where value.contains("berry"):
            return "🫐"
        case let value where value.contains("banana"):
            return "🍌"
        case let value where value.contains("beef"):
            return "🥩"
        case let value where value.contains("tomato"):
            return "🍅"
        case let value where value.contains("shrimp"):
            return "🍤"
        default:
            return "🍽️"
        }
    }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
