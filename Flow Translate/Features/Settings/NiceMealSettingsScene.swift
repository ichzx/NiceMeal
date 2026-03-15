import SwiftUI

struct NiceMealSettingsScene: View {
    @AppStorage("niceMeal.showMacroHighlights") private var showMacroHighlights = true
    @AppStorage("niceMeal.showIngredientEmoji") private var showIngredientEmoji = true
    @AppStorage("niceMeal.useGentleHaptics") private var useGentleHaptics = true

    var body: some View {
        Form {
            Section("Experience") {
                Toggle("Show macro highlights", isOn: $showMacroHighlights)
                Toggle("Show ingredient emoji", isOn: $showIngredientEmoji)
                Toggle("Use gentle haptics", isOn: $useGentleHaptics)
            }

            Section("Data") {
                LabeledContent("Storage", value: "Local first")
                LabeledContent("Design language", value: "Digest")
                LabeledContent("Current phase", value: "Foundation + Home")
            }

            Section("About") {
                LabeledContent("App", value: "NiceMeal")
                LabeledContent("Build", value: "Phase 2")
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
