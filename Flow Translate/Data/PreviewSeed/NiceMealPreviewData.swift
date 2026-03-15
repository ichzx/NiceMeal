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
                        macros: [
                            .init(kind: .protein, grams: 22, share: 0.52),
                            .init(kind: .carbs, grams: 28, share: 0.42),
                            .init(kind: .fat, grams: 10, share: 0.22)
                        ],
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
                        macros: [
                            .init(kind: .protein, grams: 31, share: 0.58),
                            .init(kind: .carbs, grams: 37, share: 0.46),
                            .init(kind: .fat, grams: 17, share: 0.30)
                        ],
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
                        macros: [
                            .init(kind: .protein, grams: 34, share: 0.60),
                            .init(kind: .carbs, grams: 48, share: 0.52),
                            .init(kind: .fat, grams: 22, share: 0.36)
                        ],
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
                        macros: [
                            .init(kind: .protein, grams: 18, share: 0.30),
                            .init(kind: .carbs, grams: 42, share: 0.50),
                            .init(kind: .fat, grams: 19, share: 0.34)
                        ],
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
                        macros: [
                            .init(kind: .protein, grams: 4, share: 0.12),
                            .init(kind: .carbs, grams: 46, share: 0.60),
                            .init(kind: .fat, grams: 16, share: 0.28)
                        ],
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
                        macros: [
                            .init(kind: .protein, grams: 39, share: 0.62),
                            .init(kind: .carbs, grams: 54, share: 0.56),
                            .init(kind: .fat, grams: 28, share: 0.38)
                        ],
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
                        macros: [
                            .init(kind: .protein, grams: 16, share: 0.28),
                            .init(kind: .carbs, grams: 48, share: 0.58),
                            .init(kind: .fat, grams: 11, share: 0.22)
                        ],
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
                        macros: [
                            .init(kind: .protein, grams: 27, share: 0.48),
                            .init(kind: .carbs, grams: 43, share: 0.54),
                            .init(kind: .fat, grams: 18, share: 0.30)
                        ],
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
                        macros: [
                            .init(kind: .protein, grams: 29, share: 0.50),
                            .init(kind: .carbs, grams: 51, share: 0.54),
                            .init(kind: .fat, grams: 24, share: 0.34)
                        ],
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
}
