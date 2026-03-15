import SwiftData

enum NiceMealModelContainer {
    static let schema = Schema([
        PersistentMealRecord.self,
        PersistentMealMacro.self,
        PersistentMealIngredient.self
    ] as [any PersistentModel.Type])

    static func make(isStoredInMemoryOnly: Bool) -> ModelContainer {
        let configuration = ModelConfiguration(
            "NiceMeal",
            schema: schema,
            isStoredInMemoryOnly: isStoredInMemoryOnly
        )

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create NiceMeal model container: \(error)")
        }
    }
}
