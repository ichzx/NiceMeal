import Foundation

enum NiceMealPreviewData {
    static func dayLog(for date: Date) -> MealDayLog {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let dayOffset = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: date)).day ?? 0

        switch abs(dayOffset) % 3 {
        case 1:
            return MealDayLog(
                date: date,
                meals: [
                    MealRecord(
                        category: .breakfast,
                        recordedAt: makeTime(on: date, hour: 8, minute: 0),
                        title: "Greek Yogurt Bowl",
                        calories: 340,
                        macros: makeMacros(protein: 22, carbs: 28, fat: 10),
                        ingredients: [
                            .init(name: "Yogurt", emoji: "🥣"),
                            .init(name: "Berries", emoji: "🫐"),
                            .init(name: "Granola", emoji: "🥜")
                        ]
                    ),
                    MealRecord(
                        category: .lunch,
                        recordedAt: makeTime(on: date, hour: 12, minute: 30),
                        title: "Chicken Salad Wrap",
                        calories: 520,
                        macros: makeMacros(protein: 31, carbs: 37, fat: 17),
                        ingredients: [
                            .init(name: "Chicken", emoji: "🍗"),
                            .init(name: "Greens", emoji: "🥬"),
                            .init(name: "Wrap", emoji: "🌯")
                        ]
                    ),
                    MealRecord(
                        category: .dinner,
                        recordedAt: makeTime(on: date, hour: 18, minute: 45),
                        title: "Salmon Rice Bowl",
                        calories: 720,
                        macros: makeMacros(protein: 34, carbs: 48, fat: 22),
                        ingredients: [
                            .init(name: "Salmon", emoji: "🍣"),
                            .init(name: "Rice", emoji: "🍚"),
                            .init(name: "Cucumber", emoji: "🥒")
                        ]
                    )
                ]
            )
        case 2:
            return MealDayLog(
                date: date,
                meals: [
                    MealRecord(
                        category: .breakfast,
                        recordedAt: makeTime(on: date, hour: 8, minute: 20),
                        title: "Avocado Toast",
                        calories: 420,
                        macros: makeMacros(protein: 18, carbs: 42, fat: 19),
                        ingredients: [
                            .init(name: "Toast", emoji: "🍞"),
                            .init(name: "Avocado", emoji: "🥑"),
                            .init(name: "Egg", emoji: "🍳")
                        ]
                    ),
                    MealRecord(
                        category: .snack,
                        recordedAt: makeTime(on: date, hour: 15, minute: 10),
                        title: "Iced Donut Break",
                        calories: 360,
                        macros: makeMacros(protein: 4, carbs: 46, fat: 16),
                        ingredients: [
                            .init(name: "Donut", emoji: "🍩"),
                            .init(name: "Icing", emoji: "🍬"),
                            .init(name: "Coffee", emoji: "☕️")
                        ]
                    ),
                    MealRecord(
                        category: .dinner,
                        recordedAt: makeTime(on: date, hour: 19, minute: 0),
                        title: "Chicken Grain Bowl",
                        calories: 960,
                        macros: makeMacros(protein: 39, carbs: 54, fat: 28),
                        ingredients: [
                            .init(name: "Chicken", emoji: "🍗"),
                            .init(name: "Grains", emoji: "🌾"),
                            .init(name: "Greens", emoji: "🥬")
                        ]
                    )
                ]
            )
        default:
            return MealDayLog(
                date: date,
                meals: [
                    MealRecord(
                        category: .breakfast,
                        recordedAt: makeTime(on: date, hour: 7, minute: 50),
                        title: "Apple Cinnamon Oats",
                        calories: 390,
                        macros: makeMacros(protein: 16, carbs: 48, fat: 11),
                        ingredients: [
                            .init(name: "Oats", emoji: "🥣"),
                            .init(name: "Apple", emoji: "🍎"),
                            .init(name: "Cinnamon", emoji: "🟤")
                        ]
                    ),
                    MealRecord(
                        category: .lunch,
                        recordedAt: makeTime(on: date, hour: 12, minute: 10),
                        title: "Turkey Sandwich",
                        calories: 510,
                        macros: makeMacros(protein: 27, carbs: 43, fat: 18),
                        ingredients: [
                            .init(name: "Turkey", emoji: "🍗"),
                            .init(name: "Bread", emoji: "🍞"),
                            .init(name: "Tomato", emoji: "🍅")
                        ]
                    ),
                    MealRecord(
                        category: .dinner,
                        recordedAt: makeTime(on: date, hour: 18, minute: 30),
                        title: "Tofu Veggie Stir-Fry",
                        calories: 760,
                        macros: makeMacros(protein: 29, carbs: 51, fat: 24),
                        ingredients: [
                            .init(name: "Tofu", emoji: "🧈"),
                            .init(name: "Veggies", emoji: "🥦"),
                            .init(name: "Rice", emoji: "🍚")
                        ]
                    )
                ]
            )
        }
    }

    private static func makeTime(on date: Date, hour: Int, minute: Int) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: start) ?? start
    }

    private static func makeMacros(protein: Int, carbs: Int, fat: Int) -> [MealMacro] {
        let total = max(protein + carbs + fat, 1)

        return [
            .init(kind: .protein, grams: protein, share: CGFloat(protein) / CGFloat(total)),
            .init(kind: .carbs, grams: carbs, share: CGFloat(carbs) / CGFloat(total)),
            .init(kind: .fat, grams: fat, share: CGFloat(fat) / CGFloat(total))
        ]
    }
}
