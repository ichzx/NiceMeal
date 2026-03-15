import Foundation

@MainActor
protocol MealLogRepository: AnyObject {
    func nearbyDates(around date: Date, daysBefore: Int, daysAfter: Int) -> [Date]
    func log(for date: Date) -> MealDayLog
    func recentLogs(limit: Int) -> [MealDayLog]
    func meal(id: UUID) -> MealRecord?
    func add(_ meal: MealRecord, to date: Date)
    func update(_ meal: MealRecord)
    func deleteMeal(id: UUID)
}
