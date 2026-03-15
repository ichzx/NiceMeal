import Foundation

extension Date {
    var niceMealIdentifier: String {
        formatted(.iso8601.year().month().day())
    }

    func niceMealDayLabel(calendar: Calendar = .current) -> String {
        if calendar.isDateInToday(self) {
            return "Today"
        }

        return formatted(.dateTime.weekday(.abbreviated))
    }

    func niceMealHeadline(calendar: Calendar = .current) -> String {
        if calendar.isDateInToday(self) {
            return "Today"
        }

        return formatted(.dateTime.month(.wide).day())
    }

    func niceMealAccessibilityLabel(calendar: Calendar = .current) -> String {
        let fullDate = formatted(.dateTime.weekday(.wide).month(.wide).day())

        if calendar.isDateInToday(self) {
            return "Today, \(fullDate)"
        }

        return fullDate
    }
}
