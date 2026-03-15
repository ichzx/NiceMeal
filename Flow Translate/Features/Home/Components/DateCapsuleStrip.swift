import SwiftUI

struct DateCapsuleStrip: View {
    let dates: [Date]
    @Binding var selectedDate: Date

    private let calendar = Calendar.current
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(dates, id: \.self) { date in
                    Button {
                        selectedDate = calendar.startOfDay(for: date)
                    } label: {
                        VStack(spacing: 4) {
                            Text(date.niceMealDayLabel(calendar: calendar))
                                .font(.caption.weight(.semibold))

                            Text(date.formatted(.dateTime.day()))
                                .font(.headline.weight(.semibold))
                        }
                        .foregroundStyle(isSelected(date) ? NiceMealColor.onAccent : .primary)
                        .frame(minWidth: 52, minHeight: dynamicTypeSize.isAccessibilitySize ? 72 : 60)
                        .padding(.horizontal, dynamicTypeSize.isAccessibilitySize ? 10 : 6)
                        .padding(.vertical, dynamicTypeSize.isAccessibilitySize ? 10 : 0)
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
                    .id(date.niceMealIdentifier)
                    .accessibilityLabel(date.niceMealAccessibilityLabel(calendar: calendar))
                    .accessibilityHint("Shows meals for this day")
                    .accessibilityAddTraits(isSelected(date) ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func isSelected(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: selectedDate)
    }
}
