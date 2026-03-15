import SwiftUI

struct NiceMealSettingsScene: View {
    var body: some View {
        Form {
            Section("About NiceMeal") {
                Text("NiceMeal keeps daily meal logging calm and easy to scan.")
                Text("You can quickly review meals, timing, macros, and ingredients without extra clutter.")
            }

            Section("App") {
                LabeledContent("Home", value: "Daily summary")
                LabeledContent("Storage", value: "On this device")
                LabeledContent("Focus", value: "Meals, macros, ingredients")
            }

            Section("Preferences") {
                Text("More preferences will appear here as meal logging grows.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
    }
}

#if DEBUG
struct NiceMealSettingsScene_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            NiceMealSettingsScene()
        }
    }
}
#endif
