import SwiftUI
import SwiftData

@main
struct NiceMealApp: App {
    private let container = AppContainer.live

    var body: some Scene {
        WindowGroup {
            RootScene(container: container)
        }
        .modelContainer(container.modelContainer)
    }
}
