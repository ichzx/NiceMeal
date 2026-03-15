import Foundation

struct MealRecognitionRequest {
    let imageData: Data
    let capturedAt: Date
}

struct MealRecognitionNutrition: Hashable {
    let calories: Int?
    let carbs: Int?
    let fat: Int?
    let protein: Int?

    init(calories: Int?, carbs: Int?, fat: Int?, protein: Int?) {
        self.calories = calories
        self.carbs = carbs
        self.fat = fat
        self.protein = protein
    }
}

struct RecognizedIngredient: Identifiable, Hashable {
    let id: UUID
    let name: String
    let emoji: String

    init(id: UUID = UUID(), name: String, emoji: String) {
        self.id = id
        self.name = name
        self.emoji = emoji
    }
}

struct MealRecognitionResult: Hashable {
    let title: String?
    let category: MealCategory?
    let recordedAt: Date?
    let nutrition: MealRecognitionNutrition
    let ingredients: [RecognizedIngredient]
}

protocol MealRecognitionService {
    func recognizeMeal(from request: MealRecognitionRequest) async throws -> MealRecognitionResult
}

enum MealRecognitionServiceError: LocalizedError, Equatable {
    case invalidImage
    case uploadFailed
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "The captured photo could not be processed."
        case .uploadFailed:
            return "The meal photo could not be uploaded."
        case .invalidResponse:
            return "The meal recognition response was incomplete."
        }
    }
}

struct MockMealRecognitionService: MealRecognitionService {
    func recognizeMeal(from request: MealRecognitionRequest) async throws -> MealRecognitionResult {
        guard !request.imageData.isEmpty else {
            throw MealRecognitionServiceError.invalidImage
        }

        try await Task.sleep(for: .seconds(1.4))
        try Task.checkCancellation()

        let sample = samples[stableIndex(for: request.imageData)]

        return MealRecognitionResult(
            title: sample.title,
            category: sample.category,
            recordedAt: request.capturedAt,
            nutrition: sample.nutrition,
            ingredients: sample.ingredients
        )
    }

    private func stableIndex(for imageData: Data) -> Int {
        let accumulator = imageData.prefix(128).reduce(into: 0) { partialResult, byte in
            partialResult = (partialResult * 31 + Int(byte)) % samples.count
        }

        return accumulator
    }

    private var samples: [MealRecognitionResult] {
        [
            MealRecognitionResult(
                title: "Salmon Rice Bowl",
                category: .lunch,
                recordedAt: nil,
                nutrition: MealRecognitionNutrition(calories: 560, carbs: 48, fat: 18, protein: 34),
                ingredients: [
                    RecognizedIngredient(name: "Salmon", emoji: "🍣"),
                    RecognizedIngredient(name: "Rice", emoji: "🍚"),
                    RecognizedIngredient(name: "Avocado", emoji: "🥑"),
                    RecognizedIngredient(name: "Cucumber", emoji: "🥒")
                ]
            ),
            MealRecognitionResult(
                title: "Avocado Egg Toast",
                category: .breakfast,
                recordedAt: nil,
                nutrition: MealRecognitionNutrition(calories: 430, carbs: 28, fat: 22, protein: 20),
                ingredients: [
                    RecognizedIngredient(name: "Bread", emoji: "🍞"),
                    RecognizedIngredient(name: "Avocado", emoji: "🥑"),
                    RecognizedIngredient(name: "Egg", emoji: "🍳"),
                    RecognizedIngredient(name: "Tomato", emoji: "🍅")
                ]
            ),
            MealRecognitionResult(
                title: "Chicken Salad Plate",
                category: .dinner,
                recordedAt: nil,
                nutrition: MealRecognitionNutrition(calories: 490, carbs: 20, fat: 24, protein: 42),
                ingredients: [
                    RecognizedIngredient(name: "Chicken", emoji: "🍗"),
                    RecognizedIngredient(name: "Greens", emoji: "🥬"),
                    RecognizedIngredient(name: "Tomato", emoji: "🍅"),
                    RecognizedIngredient(name: "Avocado", emoji: "🥑")
                ]
            ),
            MealRecognitionResult(
                title: "Yogurt Berry Bowl",
                category: .snack,
                recordedAt: nil,
                nutrition: MealRecognitionNutrition(calories: 320, carbs: 36, fat: 9, protein: 18),
                ingredients: [
                    RecognizedIngredient(name: "Yogurt", emoji: "🥣"),
                    RecognizedIngredient(name: "Blueberries", emoji: "🫐"),
                    RecognizedIngredient(name: "Banana", emoji: "🍌"),
                    RecognizedIngredient(name: "Granola", emoji: "🥣")
                ]
            )
        ]
    }
}
