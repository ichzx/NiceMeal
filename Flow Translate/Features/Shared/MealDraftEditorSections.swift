import SwiftUI

struct MealDraftEditorSections: View {
    @Binding var draft: MealDraft
    var showsPreview: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            essentialsSection
            macrosSection
            ingredientsSection

            if showsPreview {
                previewSection
            }
        }
    }

    private var essentialsSection: some View {
        NiceMealFormSectionCard(title: "Essentials", spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                Picker("Category", selection: $draft.category) {
                    ForEach(MealCategory.allCases) { category in
                        Text(category.title).tag(category)
                    }
                }
                .pickerStyle(.segmented)

                DatePicker(
                    "Time",
                    selection: $draft.recordedAt,
                    displayedComponents: [.date, .hourAndMinute]
                )

                TextField("Meal title", text: $draft.title)
                    .textInputAutocapitalization(.words)
                    .textFieldStyle(.roundedBorder)

                NiceMealNumberFieldRow(title: "Calories", value: $draft.calories, unit: "kcal")
            }
        }
    }

    private var macrosSection: some View {
        NiceMealFormSectionCard(title: "Macros", spacing: 14) {
            VStack(alignment: .leading, spacing: 14) {
                NiceMealMacroEditorRow(
                    title: "Carbs",
                    tint: NiceMealColor.macroCarbs,
                    share: draft.macroShare(for: draft.carbs),
                    value: $draft.carbs
                )
                NiceMealMacroEditorRow(
                    title: "Fat",
                    tint: NiceMealColor.macroFat,
                    share: draft.macroShare(for: draft.fat),
                    value: $draft.fat
                )
                NiceMealMacroEditorRow(
                    title: "Protein",
                    tint: NiceMealColor.macroProtein,
                    share: draft.macroShare(for: draft.protein),
                    value: $draft.protein
                )
            }
        }
    }

    private var ingredientsSection: some View {
        NiceMealFormSectionCard(title: "Ingredients", spacing: 14) {
            VStack(alignment: .leading, spacing: 14) {
                TextField("Comma separated ingredients", text: $draft.ingredientsText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(2...4)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(MealDraft.suggestedIngredients, id: \.self) { suggestion in
                            NiceMealSuggestionChip(title: suggestion) {
                                draft.appendIngredientSuggestion(suggestion)
                            }
                        }
                    }
                }
            }
        }
    }

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            NiceMealSectionHeader(title: "Preview")

            MealDigestCard(meal: draft.mealRecord)
        }
        .accessibilityElement(children: .contain)
        .accessibilityHint("Preview of the meal card")
    }
}
