import SwiftUI

struct MealHistoryScene: View {
    @ObservedObject var store: MealLogStore

    private var recentLogs: [MealDayLog] {
        store.recentLogs(limit: 8)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("History")
                    .font(NiceMealTypography.screenTitle)
                    .lineLimit(2)

                NiceMealSectionHeader(title: "Recent Days")

                if recentLogs.isEmpty {
                    ContentUnavailableView(
                        "No history yet",
                        systemImage: "calendar.badge.clock",
                        description: Text("Saved meal days will appear here.")
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                } else {
                    VStack(spacing: 16) {
                        ForEach(recentLogs) { log in
                            NavigationLink(value: NiceMealRoute.day(log.date)) {
                                MealDayDigestCard(log: log)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .background(NiceMealColor.canvas.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .niceMealDestinations(store: store)
    }
}

#if DEBUG
struct MealHistoryScene_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            MealHistoryScene(store: MealLogStore())
        }
    }
}
#endif
