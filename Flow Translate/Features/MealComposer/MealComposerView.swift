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

    @State private var draft: MealDraft
    @State private var isSaving = false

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
            _draft = State(initialValue: MealDraft(defaultDate: defaultDate))

        case let .edit(meal):
            _draft = State(initialValue: MealDraft(meal: meal))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                MealDraftEditorSections(draft: $draft)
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
                    .disabled(!draft.canSave || isSaving)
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

    private func persistDraft() {
        guard !isSaving else { return }
        isSaving = true

        switch mode {
        case .create:
            store.add(draft.mealRecord, to: draft.recordedAt)
            onComplete?(.created(date: draft.recordedAt))
        case .edit:
            store.update(draft.mealRecord)
            onComplete?(.updated(date: draft.recordedAt))
        }

        isSaving = false
        dismiss()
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
