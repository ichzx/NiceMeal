import SwiftUI

struct DateCapsuleStrip: View {
    let dates: [Date]
    @Binding var selectedDate: Date

    private let calendar = Calendar.current
    @State private var currentPage = 0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        TabView(selection: $currentPage) {
            ForEach(Array(pagedDates.enumerated()), id: \.offset) { pageIndex, pageDates in
                HStack(spacing: dynamicTypeSize.isAccessibilitySize ? 6 : 4) {
                    ForEach(pageDates, id: \.self) { date in
                        Button {
                            selectedDate = calendar.startOfDay(for: date)
                        } label: {
                            VStack(spacing: 2) {
                                Text(date.niceMealDayLabel(calendar: calendar))
                                    .font(.caption2.weight(.semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.55)

                                Text(date.formatted(.dateTime.day()))
                                    .font(.subheadline.weight(.semibold))
                                    .monospacedDigit()
                            }
                            .foregroundStyle(isSelected(date) ? NiceMealColor.onAccent : .primary)
                            .frame(maxWidth: .infinity, minHeight: dynamicTypeSize.isAccessibilitySize ? 60 : 46)
                            .padding(.horizontal, dynamicTypeSize.isAccessibilitySize ? 4 : 2)
                            .padding(.vertical, dynamicTypeSize.isAccessibilitySize ? 6 : 4)
                            .background(
                                RoundedRectangle(cornerRadius: NiceMealRadius.capsule, style: .continuous)
                                    .fill(isSelected(date) ? NiceMealColor.accent : NiceMealColor.elevated)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: NiceMealRadius.capsule, style: .continuous)
                                    .stroke(
                                        isSelected(date) ? NiceMealColor.accentBorder : NiceMealColor.strokeSubtle,
                                        lineWidth: 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(date.niceMealAccessibilityLabel(calendar: calendar))
                        .accessibilityHint("Shows meals for this day")
                        .accessibilityAddTraits(isSelected(date) ? .isSelected : [])
                    }
                }
                .tag(pageIndex)
                .padding(.vertical, 2)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: dynamicTypeSize.isAccessibilitySize ? 76 : 60)
        .onAppear {
            syncCurrentPage()
        }
        .onChange(of: selectedDate) { _, _ in
            syncCurrentPage()
        }
    }

    private func isSelected(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: selectedDate)
    }

    private var pagedDates: [[Date]] {
        stride(from: 0, to: dates.count, by: 7).map { startIndex in
            let endIndex = min(dates.count, startIndex + 7)
            return Array(dates[startIndex..<endIndex])
        }
    }

    private func syncCurrentPage() {
        guard let pageIndex = pagedDates.firstIndex(where: { pageDates in
            pageDates.contains { date in
                calendar.isDate(date, inSameDayAs: selectedDate)
            }
        }) else {
            currentPage = 0
            return
        }

        currentPage = pageIndex
    }
}
