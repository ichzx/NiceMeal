import SwiftData

struct AppContainer {
    let modelContainer: ModelContainer
    let mealLogStore: MealLogStore

    init(isPreview: Bool) {
        let container = NiceMealModelContainer.make(isStoredInMemoryOnly: isPreview)
        self.modelContainer = container
        self.mealLogStore = MealLogStore(
            modelContainer: container,
            seedMode: isPreview ? .previewData : .empty
        )
    }

    static let live = AppContainer(isPreview: false)
    static let preview = AppContainer(isPreview: true)
}
