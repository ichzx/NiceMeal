import Combine
import SwiftUI

struct HomeScene: View {
    @ObservedObject var store: MealLogStore
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var composerMode: MealComposerMode?
    @State private var lastHandledMutationID: UUID?
    @State private var feedbackTrigger = 0
    @StateObject private var bannerController = NiceMealBannerController()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(store: MealLogStore) {
        self.store = store
    }

    var body: some View {
        ScrollViewReader { proxy in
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
                                    composerMode = .create(defaultDate: selectedDate)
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
            .onAppear {
                proxy.scrollTo(selectedDate.niceMealIdentifier, anchor: .center)
            }
            .onChange(of: selectedDate) { _, newValue in
                let scrollAction = {
                    proxy.scrollTo(newValue.niceMealIdentifier, anchor: .center)
                }

                if reduceMotion {
                    scrollAction()
                } else {
                    withAnimation(.snappy) {
                        scrollAction()
                    }
                }
            }
        }
        .background(NiceMealColor.canvas.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    composerMode = .create(defaultDate: selectedDate)
                } label: {
                    Label("Add Meal", systemImage: "plus")
                }
            }
        }
        .sheet(item: $composerMode) { mode in
            MealComposerView(store: store, mode: mode)
        }
        .niceMealBannerOverlay(using: bannerController)
        .sensoryFeedback(.success, trigger: feedbackTrigger)
        .onReceive(store.$latestMutation.compactMap { $0 }) { mutation in
            handleMutation(mutation)
        }
        .niceMealDestinations(store: store)
    }

    private var visibleDates: [Date] {
        store.nearbyDates(around: selectedDate, daysBefore: 14, daysAfter: 14)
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
            selectedDate = Calendar.current.startOfDay(for: mutation.date)
        }

        bannerController.show(mutation)
        feedbackTrigger += 1
    }
}

#if DEBUG
struct HomeScene_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HomeScene(store: MealLogStore())
        }
    }
}
#endif
