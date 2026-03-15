import Combine
import SwiftUI

struct HomeScene: View {
    @ObservedObject var store: MealLogStore
    let onAddMeal: () -> Void
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var lastHandledMutationID: UUID?
    @State private var feedbackTrigger = 0
    @StateObject private var bannerController = NiceMealBannerController()

    init(store: MealLogStore, onAddMeal: @escaping () -> Void) {
        self.store = store
        self.onAddMeal = onAddMeal
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(selectedDate.niceMealHeadline())
                    .font(NiceMealTypography.screenTitle)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                DateCapsuleStrip(
                    dates: visibleDates,
                    selectedDate: $selectedDate
                )
                .padding(.bottom, 2)

                DailySummaryHeroCard(log: dayLog)

                VStack(alignment: .leading, spacing: 14) {
                    NiceMealSectionHeader(title: "Logged Meals")

                    if dayLog.meals.isEmpty {
                        ContentUnavailableView {
                            Label("No meals yet", systemImage: "fork.knife.circle")
                        } description: {
                            Text("Start logging meals for \(selectedDate.niceMealHeadline()).")
                        } actions: {
                            Button("Add Meal") {
                                onAddMeal()
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(dayLog.meals) { meal in
                                NavigationLink(value: NiceMealRoute.meal(meal.id)) {
                                    MealDigestCard(meal: meal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
        .background(NiceMealColor.canvas)
        .background(NiceMealColor.canvas.ignoresSafeArea())
        .niceMealBannerOverlay(using: bannerController)
        .sensoryFeedback(.success, trigger: feedbackTrigger)
        .onReceive(store.$latestMutation.compactMap { $0 }) { mutation in
            handleMutation(mutation)
        }
        .niceMealDestinations(store: store)
    }

    private var visibleDates: [Date] {
        let today = Calendar.current.startOfDay(for: Date())

        return store.nearbyDates(around: today, daysBefore: 83, daysAfter: 0)
    }

    private var dayLog: MealDayLog {
        store.log(for: selectedDate)
    }

    private func handleMutation(_ mutation: MealMutationEvent) {
        guard lastHandledMutationID != mutation.id else {
            return
        }

        lastHandledMutationID = mutation.id

        if mutation.kind == .created || mutation.kind == .updated {
            let normalizedDate = Calendar.current.startOfDay(for: mutation.date)
            let today = Calendar.current.startOfDay(for: Date())
            selectedDate = min(normalizedDate, today)
        }

        bannerController.show(mutation)
        feedbackTrigger += 1
    }
}

#if DEBUG
struct HomeScene_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HomeScene(store: MealLogStore(), onAddMeal: {})
        }
    }
}
#endif
