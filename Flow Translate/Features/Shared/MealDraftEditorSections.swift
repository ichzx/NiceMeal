import SwiftUI

struct MealDraftEditorSections: View {
    @Binding var draft: MealDraft
    var showsPreview: Bool = true

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            essentialsSection
            macrosSection
            ingredientsSection
        }
		.padding()
    }

    private var essentialsSection: some View {
        NiceMealFormSectionCard(title: "Essentials", spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                if usesCompactEditorLayout {
                    compactCategoryPicker
                    compactRecordedAtSection
                } else {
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
                }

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

    private var usesCompactEditorLayout: Bool {
        !showsPreview || horizontalSizeClass == .compact || dynamicTypeSize.isAccessibilitySize
    }

    private var compactCategoryPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Category")
                .font(.subheadline.weight(.medium))

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 10),
                    GridItem(.flexible(), spacing: 10)
                ],
                spacing: 10
            ) {
                ForEach(MealCategory.allCases) { category in
                    Button {
                        draft.category = category
                    } label: {
                        Text(category.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(category == draft.category ? NiceMealColor.accent : .primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                                    .fill(category == draft.category ? NiceMealColor.accentSoft : NiceMealColor.surfacePrimary)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                                    .stroke(
                                        category == draft.category ? NiceMealColor.accentBorder : NiceMealColor.strokeSubtle,
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var compactRecordedAtSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            compactPickerRow(title: "Date") {
                DatePicker(
                    "Date",
                    selection: $draft.recordedAt,
                    displayedComponents: .date
                )
                .labelsHidden()
                .datePickerStyle(.compact)
            }

            compactPickerRow(title: "Time") {
                DatePicker(
                    "Time",
                    selection: $draft.recordedAt,
                    displayedComponents: .hourAndMinute
                )
                .labelsHidden()
                .datePickerStyle(.compact)
            }
        }
    }

    private func compactPickerRow<PickerContent: View>(
        title: String,
        @ViewBuilder picker: () -> PickerContent
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.medium))

            HStack {
                picker()
                    .tint(NiceMealColor.accent)

                Spacer(minLength: 0)
            }
        }
    }
}
