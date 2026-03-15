import Combine
import SwiftUI

struct MealDetailScene: View {
    @ObservedObject var store: MealLogStore
    let mealID: UUID

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var composerMode: MealComposerMode?
    @State private var isDeleteConfirmationPresented = false
    @State private var lastHandledMutationID: UUID?
    @State private var feedbackTrigger = 0
    @StateObject private var bannerController = NiceMealBannerController()

    var body: some View {
        Group {
            if let meal {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        NiceMealCardSurface(cornerRadius: NiceMealRadius.hero, shadowOpacity: 0.04) {
                            VStack(alignment: .leading, spacing: 18) {
                                if dynamicTypeSize.isAccessibilitySize {
                                    VStack(alignment: .leading, spacing: 12) {
                                        titleArea(for: meal)
                                        calorieArea(for: meal, alignment: .leading)
                                    }
                                } else {
                                    HStack(alignment: .top, spacing: 12) {
                                        titleArea(for: meal)

                                        Spacer(minLength: 0)

                                        calorieArea(for: meal, alignment: .trailing)
                                    }
                                }

                                Text(meal.recordedAt.formatted(.dateTime.hour().minute()))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                Group {
                                    if dynamicTypeSize.isAccessibilitySize {
                                        VStack(spacing: 12) {
                                            ForEach(meal.macros) { macro in
                                                NiceMealMacroMeter(macro: macro)
                                            }
                                        }
                                    } else {
                                        HStack(spacing: 12) {
                                            ForEach(meal.macros) { macro in
                                                NiceMealMacroMeter(macro: macro)
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(20)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            NiceMealSectionHeader(title: "Ingredients")

                            ingredientGrid(for: meal)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                }
            } else {
                ContentUnavailableView(
                    "Meal unavailable",
                    systemImage: "fork.knife.circle",
                    description: Text("This record may have been removed.")
                )
                .padding(.horizontal, 24)
            }
        }
        .background(NiceMealColor.canvas.ignoresSafeArea())
        .navigationTitle("Meal")
        .navigationBarTitleDisplayMode(.inline)
        .niceMealBannerOverlay(using: bannerController)
        .sensoryFeedback(.success, trigger: feedbackTrigger)
        .onReceive(store.$latestMutation.compactMap { $0 }) { mutation in
            handleMutation(mutation)
        }
        .toolbar {
            if meal != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Edit", systemImage: "pencil") {
                            if let meal {
                                composerMode = .edit(meal: meal)
                            }
                        }

                        Button("Delete", systemImage: "trash", role: .destructive) {
                            isDeleteConfirmationPresented = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("Meal actions")
                }
            }
        }
        .sheet(item: $composerMode) { mode in
            MealComposerView(store: store, mode: mode)
        }
        .confirmationDialog(
            "Delete this meal?",
            isPresented: $isDeleteConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Delete Meal", role: .destructive) {
                store.deleteMeal(id: mealID)
                dismiss()
            }

            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action can't be undone.")
        }
    }

    private var meal: MealRecord? {
        store.meal(id: mealID)
    }

    private func ingredientGrid(for meal: MealRecord) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 12)], spacing: 12) {
            ForEach(meal.ingredients) { ingredient in
                NiceMealCardSurface(fill: NiceMealColor.surfacePrimary) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(ingredient.emoji)
                            .font(.largeTitle)
                            .accessibilityHidden(true)

                        Text(ingredient.name)
                            .font(.subheadline.weight(.medium))
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Ingredient: \(ingredient.name)")
            }
        }
    }

    private func titleArea(for meal: MealRecord) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meal.category.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(NiceMealColor.accent)

            Text(meal.title)
                .font(.title2.weight(.bold))
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 2)
        }
    }

    private func calorieArea(for meal: MealRecord, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text("\(meal.calories)")
                .font(.title.weight(.bold))
                .monospacedDigit()

            Text("kcal")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }

    private func handleMutation(_ mutation: MealMutationEvent) {
        guard lastHandledMutationID != mutation.id else {
            return
        }

        lastHandledMutationID = mutation.id

        guard mutation.mealID == mealID else {
            return
        }

        if mutation.kind == .updated {
            bannerController.show(mutation)
            feedbackTrigger += 1
        }
    }
}

#if DEBUG
struct MealDetailScene_Previews: PreviewProvider {
    static var previews: some View {
        let store = MealLogStore()
        NavigationStack {
            MealDetailScene(
                store: store,
                mealID: store.log(for: Date()).meals[0].id
            )
        }
    }
}
#endif
