import SwiftUI

struct RootScene: View {
    let container: AppContainer
    @State private var selectedTab: RootTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: RootTab.home.systemImage, value: RootTab.home) {
                NavigationStack {
                    HomeScene(store: container.mealLogStore)
                }
            }

            Tab("History", systemImage: RootTab.history.systemImage, value: RootTab.history) {
                NavigationStack {
                    MealHistoryScene(store: container.mealLogStore)
                }
            }

            Tab("Settings", systemImage: RootTab.settings.systemImage, value: RootTab.settings) {
                NavigationStack {
                    NiceMealSettingsScene()
                }
            }
        }
        .tint(NiceMealColor.accent)
    }
}

#if DEBUG
struct RootScene_Previews: PreviewProvider {
    static var previews: some View {
        RootScene(container: .preview)
    }
}
#endif
