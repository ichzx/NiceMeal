import Combine
import SwiftUI

struct MealDayDetailScene: View {
    @ObservedObject var store: MealLogStore
    let date: Date

    @State private var lastHandledMutationID: UUID?
    @State private var feedbackTrigger = 0
    @StateObject private var bannerController = NiceMealBannerController()

    private var log: MealDayLog {
        store.log(for: date)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(date.formatted(.dateTime.month(.wide).day()))
                    .font(NiceMealTypography.screenTitle)

                DailySummaryHeroCard(log: log)

                VStack(alignment: .leading, spacing: 14) {
                    NiceMealSectionHeader(title: "Logged Meals")

                    if log.meals.isEmpty {
                        ContentUnavailableView(
                            "No meals on this day",
                            systemImage: "calendar",
                            description: Text("Meals you save for this date will appear here.")
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(log.meals) { meal in
                                NavigationLink(value: NiceMealRoute.meal(meal.id)) {
                                    MealDigestCard(meal: meal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .background(NiceMealColor.canvas.ignoresSafeArea())
        .navigationTitle("Day")
        .navigationBarTitleDisplayMode(.inline)
        .niceMealBannerOverlay(using: bannerController)
        .sensoryFeedback(.success, trigger: feedbackTrigger)
        .onReceive(store.$latestMutation.compactMap { $0 }) { mutation in
            handleMutation(mutation)
        }
        .niceMealDestinations(store: store)
    }

    private func handleMutation(_ mutation: MealMutationEvent) {
        guard lastHandledMutationID != mutation.id else {
            return
        }

        guard Calendar.current.isDate(mutation.date, inSameDayAs: date) else {
            return
        }

        lastHandledMutationID = mutation.id
        bannerController.show(mutation)
        feedbackTrigger += 1
    }
}

#if DEBUG
struct MealDayDetailScene_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            MealDayDetailScene(store: MealLogStore(), date: Date())
        }
    }
}
#endif
