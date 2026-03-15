import SwiftUI

struct RootScene: View {
    let container: AppContainer
    @State private var selectedTab: RootTab = .home
    @State private var lastContentTab: RootTab = .home
    @State private var isCapturePresented = false

    var body: some View {
        TabView(selection: tabSelection) {
            Tab("Home", systemImage: RootTab.home.systemImage, value: RootTab.home) {
                homeRoot
            }

            Tab("History", systemImage: RootTab.history.systemImage, value: RootTab.history) {
                historyRoot
            }

            Tab("Settings", systemImage: RootTab.settings.systemImage, value: RootTab.settings) {
                settingsRoot
            }

            Tab("Add", systemImage: "plus", value: RootTab.addAction, role: .search) {
                mirroredRoot(for: lastContentTab)
            }
        }
        .tint(NiceMealColor.accent)
        .fullScreenCover(
            isPresented: $isCapturePresented,
            onDismiss: {
                restoreSelectedTab()
            }
        ) {
            MealCaptureScene(
                store: container.mealLogStore,
                recognitionService: container.mealRecognitionService
            )
        }
    }

    private func presentAddCapture() {
        guard !isCapturePresented else { return }
        selectedTab = lastContentTab
        isCapturePresented = true
    }

    private func restoreSelectedTab() {
        let returnTab = lastContentTab

        Task { @MainActor in
            selectedTab = returnTab
            await Task.yield()
            selectedTab = returnTab

            try? await Task.sleep(for: .milliseconds(120))
            selectedTab = returnTab
        }
    }

    private var tabSelection: Binding<RootTab> {
        Binding(
            get: { selectedTab },
            set: { newValue in
                guard newValue != .addAction else {
                    let returnTab = lastContentTab

                    Task { @MainActor in
                        selectedTab = returnTab
                        presentAddCapture()
                    }
                    return
                }

                lastContentTab = newValue
                selectedTab = newValue
            }
        )
    }

    private var homeRoot: some View {
        NavigationStack {
            HomeScene(store: container.mealLogStore) {
                presentAddCapture()
            }
        }
    }

    private var historyRoot: some View {
        NavigationStack {
            MealHistoryScene(store: container.mealLogStore)
        }
    }

    private var settingsRoot: some View {
        NavigationStack {
            NiceMealSettingsScene()
        }
    }

    @ViewBuilder
    private func mirroredRoot(for tab: RootTab) -> some View {
        switch tab {
        case .home:
            homeRoot
        case .history:
            historyRoot
        case .settings:
            settingsRoot
        case .addAction:
            homeRoot
        }
    }
}

#if DEBUG
struct RootScene_Previews: PreviewProvider {
    static var previews: some View {
        RootScene(container: .preview)
    }
}
#endif
