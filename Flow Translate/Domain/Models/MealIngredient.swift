import Foundation

struct MealIngredient: Identifiable, Hashable {
    let id: UUID
    let name: String
    let emoji: String

    init(id: UUID = UUID(), name: String, emoji: String) {
        self.id = id
        self.name = name
        self.emoji = emoji
    }
}
