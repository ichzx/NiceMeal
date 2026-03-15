import Foundation

struct MealDayLog: Identifiable, Hashable {
    let date: Date
    let meals: [MealRecord]

    var id: String {
        date.formatted(.iso8601.year().month().day())
    }

    var totalCalories: Int {
        meals.reduce(0) { $0 + $1.calories }
    }

    var mealCount: Int {
        meals.count
    }

    var ingredientCount: Int {
        Set(meals.flatMap(\.ingredients).map(\.name)).count
    }

    var totalCarbs: Int {
        totalGrams(for: .carbs)
    }

    var totalFat: Int {
        totalGrams(for: .fat)
    }

    var totalProtein: Int {
        totalGrams(for: .protein)
    }

    var summaryMacros: [MealMacro] {
        let maxValue = max(totalCarbs, totalFat, totalProtein, 1)

        return [
            MealMacro(kind: .carbs, grams: totalCarbs, share: CGFloat(totalCarbs) / CGFloat(maxValue)),
            MealMacro(kind: .fat, grams: totalFat, share: CGFloat(totalFat) / CGFloat(maxValue)),
            MealMacro(kind: .protein, grams: totalProtein, share: CGFloat(totalProtein) / CGFloat(maxValue))
        ]
    }

    var featuredIngredients: [MealIngredient] {
        let flattened = meals.flatMap(\.ingredients)
        let counts = Dictionary(grouping: flattened, by: \.name).mapValues(\.count)
        var firstSeen = [String: MealIngredient]()
        var firstOrder = [String: Int]()

        for (index, ingredient) in flattened.enumerated() {
            if firstSeen[ingredient.name] == nil {
                firstSeen[ingredient.name] = ingredient
                firstOrder[ingredient.name] = index
            }
        }

        return firstSeen.keys
            .sorted { lhs, rhs in
                let lhsCount = counts[lhs] ?? 0
                let rhsCount = counts[rhs] ?? 0
                if lhsCount != rhsCount {
                    return lhsCount > rhsCount
                }
                return (firstOrder[lhs] ?? 0) < (firstOrder[rhs] ?? 0)
            }
            .compactMap { firstSeen[$0] }
    }

    var primaryIngredient: MealIngredient? {
        featuredIngredients.first
    }

    var surroundingIngredients: [MealIngredient] {
        Array(featuredIngredients.dropFirst().prefix(4))
    }

    var overflowIngredientCount: Int {
        max(0, ingredientCount - 5)
    }

    var mealWindowText: String {
        guard
            let first = meals.map(\.recordedAt).min(),
            let last = meals.map(\.recordedAt).max()
        else {
            return "No meals"
        }

        return "\(first.formatted(.dateTime.hour().minute())) - \(last.formatted(.dateTime.hour().minute()))"
    }

    func adding(_ meal: MealRecord) -> MealDayLog {
        let updated = (meals + [meal]).sorted { lhs, rhs in
            lhs.recordedAt < rhs.recordedAt
        }

        return MealDayLog(date: date, meals: updated)
    }

    private func totalGrams(for kind: MacroKind) -> Int {
        meals
            .flatMap(\.macros)
            .filter { $0.kind == kind }
            .reduce(0) { $0 + $1.grams }
    }
}
