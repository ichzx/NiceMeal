import SwiftUI

enum MealComposerMode: Hashable, Identifiable {
    case create(defaultDate: Date)
    case edit(meal: MealRecord)

    var id: String {
        switch self {
        case let .create(defaultDate):
            return "create-\(defaultDate.niceMealIdentifier)"
        case let .edit(meal):
            return "edit-\(meal.id.uuidString)"
        }
    }
}

enum MealComposerResult {
    case created(date: Date)
    case updated(date: Date)
}

struct MealComposerView: View {
    @ObservedObject var store: MealLogStore
    let mode: MealComposerMode
    let onComplete: ((MealComposerResult) -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var category: MealCategory
    @State private var recordedAt: Date
    @State private var title: String
    @State private var calories: Int
    @State private var carbs: Int
    @State private var fat: Int
    @State private var protein: Int
    @State private var ingredientsText: String
    @State private var isSaving = false

    private let draftMealID: UUID

    init(
        store: MealLogStore,
        mode: MealComposerMode,
        onComplete: ((MealComposerResult) -> Void)? = nil
    ) {
        self.store = store
        self.mode = mode
        self.onComplete = onComplete

        switch mode {
        case let .create(defaultDate):
            draftMealID = UUID()
            _category = State(initialValue: .breakfast)
            _recordedAt = State(initialValue: Self.defaultRecordedAt(for: defaultDate))
            _title = State(initialValue: "")
            _calories = State(initialValue: 420)
            _carbs = State(initialValue: 40)
            _fat = State(initialValue: 16)
            _protein = State(initialValue: 24)
            _ingredientsText = State(initialValue: "")

        case let .edit(meal):
            draftMealID = meal.id
            _category = State(initialValue: meal.category)
            _recordedAt = State(initialValue: meal.recordedAt)
            _title = State(initialValue: meal.title)
            _calories = State(initialValue: meal.calories)
            _carbs = State(initialValue: Self.grams(for: .carbs, in: meal))
            _fat = State(initialValue: Self.grams(for: .fat, in: meal))
            _protein = State(initialValue: Self.grams(for: .protein, in: meal))
            _ingredientsText = State(initialValue: meal.ingredients.map(\.name).joined(separator: ", "))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    essentialsSection
                    macrosSection
                    ingredientsSection
                    previewSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .background(NiceMealColor.canvas.ignoresSafeArea())
            .navigationTitle(screenTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        persistDraft()
                    } label: {
                        if isSaving {
                            ProgressView()
                                .controlSize(.small)
                        } else {
                            Text(saveLabel)
                        }
                    }
                    .disabled(!canSave || isSaving)
                }
            }
        }
        .presentationDetents([.large])
        .interactiveDismissDisabled(isSaving)
    }

    private var screenTitle: String {
        switch mode {
        case .create:
            return "New Meal"
        case .edit:
            return "Edit Meal"
        }
    }

    private var saveLabel: String {
        switch mode {
        case .create:
            return "Add"
        case .edit:
            return "Save"
        }
    }

    private var essentialsSection: some View {
        NiceMealFormSectionCard(title: "Essentials", spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                Picker("Category", selection: $category) {
                    ForEach(MealCategory.allCases) { category in
                        Text(category.title).tag(category)
                    }
                }
                .pickerStyle(.segmented)

                DatePicker(
                    "Time",
                    selection: $recordedAt,
                    displayedComponents: [.date, .hourAndMinute]
                )

                TextField("Meal title", text: $title)
                    .textInputAutocapitalization(.words)
                    .textFieldStyle(.roundedBorder)

                NiceMealNumberFieldRow(title: "Calories", value: $calories, unit: "kcal")
            }
        }
    }

    private var macrosSection: some View {
        NiceMealFormSectionCard(title: "Macros", spacing: 14) {
            VStack(alignment: .leading, spacing: 14) {
                NiceMealMacroEditorRow(
                    title: "Carbs",
                    tint: NiceMealColor.macroCarbs,
                    share: macroShare(for: carbs),
                    value: $carbs
                )
                NiceMealMacroEditorRow(
                    title: "Fat",
                    tint: NiceMealColor.macroFat,
                    share: macroShare(for: fat),
                    value: $fat
                )
                NiceMealMacroEditorRow(
                    title: "Protein",
                    tint: NiceMealColor.macroProtein,
                    share: macroShare(for: protein),
                    value: $protein
                )
            }
        }
    }

    private var ingredientsSection: some View {
        NiceMealFormSectionCard(title: "Ingredients", spacing: 14) {
            VStack(alignment: .leading, spacing: 14) {
                TextField("Comma separated ingredients", text: $ingredientsText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(2...4)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(suggestedIngredients, id: \.self) { suggestion in
                            NiceMealSuggestionChip(title: suggestion) {
                                appendIngredientSuggestion(suggestion)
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

            MealDigestCard(meal: draftMeal)
        }
        .accessibilityElement(children: .contain)
        .accessibilityHint("Preview of the meal card")
    }

    private var draftMeal: MealRecord {
        let macroValues = [
            MealMacro(kind: .carbs, grams: carbs, share: macroShare(for: carbs)),
            MealMacro(kind: .fat, grams: fat, share: macroShare(for: fat)),
            MealMacro(kind: .protein, grams: protein, share: macroShare(for: protein))
        ]

        return MealRecord(
            id: draftMealID,
            category: category,
            recordedAt: recordedAt,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Untitled Meal" : title,
            calories: calories,
            macros: macroValues,
            ingredients: parsedIngredients.isEmpty ? [.init(name: "Meal", emoji: "🍽️")] : parsedIngredients
        )
    }

    private var parsedIngredients: [MealIngredient] {
        ingredientsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { MealIngredient(name: $0, emoji: emoji(for: $0)) }
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && calories > 0
    }

    private var suggestedIngredients: [String] {
        ["Avocado", "Egg", "Rice", "Chicken", "Greens", "Yogurt"]
    }

    private func persistDraft() {
        guard !isSaving else { return }
        isSaving = true

        switch mode {
        case .create:
            store.add(draftMeal, to: recordedAt)
            onComplete?(.created(date: recordedAt))
        case .edit:
            store.update(draftMeal)
            onComplete?(.updated(date: recordedAt))
        }

        isSaving = false
        dismiss()
    }

    private func appendIngredientSuggestion(_ suggestion: String) {
        let current = ingredientsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !current.contains(suggestion) else { return }

        ingredientsText = (current + [suggestion]).joined(separator: ", ")
    }

    private func macroShare(for value: Int) -> CGFloat {
        let maxValue = max(carbs, fat, protein, 1)
        return CGFloat(value) / CGFloat(maxValue)
    }

    private func emoji(for ingredient: String) -> String {
        let lowered = ingredient.lowercased()

        switch lowered {
        case let value where value.contains("avocado"):
            return "🥑"
        case let value where value.contains("egg"):
            return "🍳"
        case let value where value.contains("rice"):
            return "🍚"
        case let value where value.contains("chicken"):
            return "🍗"
        case let value where value.contains("green"):
            return "🥬"
        case let value where value.contains("yogurt"):
            return "🥣"
        case let value where value.contains("salmon"):
            return "🍣"
        case let value where value.contains("bread") || value.contains("toast"):
            return "🍞"
        case let value where value.contains("berry"):
            return "🫐"
        default:
            return "🍽️"
        }
    }

    private static func grams(for kind: MacroKind, in meal: MealRecord) -> Int {
        meal.macros.first(where: { $0.kind == kind })?.grams ?? 0
    }

    private static func defaultRecordedAt(for date: Date) -> Date {
        let calendar = Calendar.current
        let normalized = calendar.startOfDay(for: date)
        return calendar.date(bySettingHour: 12, minute: 0, second: 0, of: normalized) ?? normalized
    }
}

#if DEBUG
struct MealComposerView_Previews: PreviewProvider {
    static var previews: some View {
        MealComposerView(
            store: MealLogStore(),
            mode: .create(defaultDate: Date())
        )
    }
}
#endif
