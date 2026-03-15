import Combine
import Foundation
import SwiftData

@MainActor
final class MealLogStore: ObservableObject, MealLogRepository {
    enum SeedMode {
        case empty
        case previewData
    }

    private let calendar = Calendar.current
    private let modelContext: ModelContext

    @Published private(set) var latestMutation: MealMutationEvent?

    init(modelContainer: ModelContainer, seedReferenceDate: Date = Date(), seedMode: SeedMode = .empty) {
        self.modelContext = modelContainer.mainContext
        seedIfNeeded(around: seedReferenceDate, mode: seedMode)
    }

    convenience init(
        referenceDate: Date = Date(),
        isStoredInMemoryOnly: Bool = true,
        seedMode: SeedMode = .previewData
    ) {
        self.init(
            modelContainer: NiceMealModelContainer.make(isStoredInMemoryOnly: isStoredInMemoryOnly),
            seedReferenceDate: referenceDate,
            seedMode: seedMode
        )
    }

    func nearbyDates(around date: Date, daysBefore: Int = 14, daysAfter: Int = 14) -> [Date] {
        let anchor = calendar.startOfDay(for: date)

        return (-daysBefore...daysAfter).compactMap {
            calendar.date(byAdding: .day, value: $0, to: anchor)
        }
    }

    func log(for date: Date) -> MealDayLog {
        let normalized = calendar.startOfDay(for: date)
        let meals = fetchRecords(for: normalized).map(\.domainModel)

        return MealDayLog(
            date: normalized,
            meals: meals.sorted { lhs, rhs in
                lhs.recordedAt < rhs.recordedAt
            }
        )
    }

    func recentLogs(limit: Int) -> [MealDayLog] {
        let descriptor = FetchDescriptor<PersistentMealRecord>(
            sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]
        )

        guard let records = try? modelContext.fetch(descriptor) else {
            assertionFailure("Failed to fetch recent meal records.")
            return []
        }

        var seenDays = Set<String>()
        var dates = [Date]()

        for record in records {
            let normalized = calendar.startOfDay(for: record.recordedAt)
            let identifier = normalized.niceMealIdentifier

            if seenDays.insert(identifier).inserted {
                dates.append(normalized)
            }

            if dates.count == limit {
                break
            }
        }

        return dates.map { log(for: $0) }
    }

    func meal(id: UUID) -> MealRecord? {
        fetchRecord(id: id)?.domainModel
    }

    func add(_ meal: MealRecord, to date: Date) {
        let normalizedDate = alignedDate(for: meal.recordedAt, using: date)
        let storedMeal = MealRecord(
            id: meal.id,
            category: meal.category,
            recordedAt: normalizedDate,
            title: meal.title,
            calories: meal.calories,
            macros: meal.macros,
            ingredients: meal.ingredients
        )

        modelContext.insert(PersistentMealRecord(domainModel: storedMeal))
        latestMutation = MealMutationEvent(
            kind: .created,
            mealID: storedMeal.id,
            mealTitle: storedMeal.title,
            date: storedMeal.recordedAt
        )
        saveContext()
    }

    func update(_ meal: MealRecord) {
        guard let existingRecord = fetchRecord(id: meal.id) else {
            add(meal, to: meal.recordedAt)
            return
        }

        replace(existingRecord, with: meal)
        latestMutation = MealMutationEvent(
            kind: .updated,
            mealID: meal.id,
            mealTitle: meal.title,
            date: meal.recordedAt
        )
        saveContext()
    }

    func deleteMeal(id: UUID) {
        guard let existingRecord = fetchRecord(id: id) else {
            return
        }

        let deletedMeal = existingRecord.domainModel
        modelContext.delete(existingRecord)
        latestMutation = MealMutationEvent(
            kind: .deleted,
            mealID: deletedMeal.id,
            mealTitle: deletedMeal.title,
            date: deletedMeal.recordedAt
        )
        saveContext()
    }

    private func fetchRecords(for date: Date) -> [PersistentMealRecord] {
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start

        let descriptor = FetchDescriptor<PersistentMealRecord>(
            predicate: #Predicate<PersistentMealRecord> {
                $0.recordedAt >= start && $0.recordedAt < end
            },
            sortBy: [SortDescriptor(\.recordedAt)]
        )

        guard let records = try? modelContext.fetch(descriptor) else {
            assertionFailure("Failed to fetch meal records for day \(start).")
            return []
        }

        return records
    }

    private func fetchRecord(id: UUID) -> PersistentMealRecord? {
        let descriptor = FetchDescriptor<PersistentMealRecord>(
            predicate: #Predicate<PersistentMealRecord> {
                $0.id == id
            }
        )

        return try? modelContext.fetch(descriptor).first
    }

    private func replace(_ existingRecord: PersistentMealRecord, with meal: MealRecord) {
        for macro in existingRecord.macros {
            modelContext.delete(macro)
        }

        for ingredient in existingRecord.ingredients {
            modelContext.delete(ingredient)
        }

        existingRecord.categoryRawValue = meal.category.rawValue
        existingRecord.recordedAt = meal.recordedAt
        existingRecord.title = meal.title
        existingRecord.calories = meal.calories
        existingRecord.macros = meal.macros.enumerated().map { index, macro in
            PersistentMealMacro(
                id: macro.id,
                kindRawValue: macro.kind.rawValue,
                grams: macro.grams,
                sortOrder: index,
                meal: existingRecord
            )
        }
        existingRecord.ingredients = meal.ingredients.enumerated().map { index, ingredient in
            PersistentMealIngredient(
                id: ingredient.id,
                name: ingredient.name,
                emoji: ingredient.emoji,
                sortOrder: index,
                meal: existingRecord
            )
        }
    }

    private func seedIfNeeded(around referenceDate: Date, mode: SeedMode) {
        guard mode == .previewData else {
            return
        }

        let descriptor = FetchDescriptor<PersistentMealRecord>()
        let existingCount = (try? modelContext.fetchCount(descriptor)) ?? 0

        guard existingCount == 0 else {
            return
        }

        let anchor = calendar.startOfDay(for: referenceDate)
        let dates = (-14...14).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: anchor)
        }

        for date in dates {
            for meal in NiceMealPreviewData.dayLog(for: date).meals {
                modelContext.insert(PersistentMealRecord(domainModel: meal))
            }
        }

        do {
            try modelContext.save()
        } catch {
            assertionFailure("Failed to seed preview meals: \(error)")
        }
    }

    private func saveContext() {
        do {
            try modelContext.save()
            objectWillChange.send()
        } catch {
            assertionFailure("Failed to save meal changes: \(error)")
        }
    }

    private func alignedDate(for recordedAt: Date, using selectedDay: Date) -> Date {
        let components = calendar.dateComponents([.hour, .minute, .second], from: recordedAt)
        let normalized = calendar.startOfDay(for: selectedDay)

        return calendar.date(
            bySettingHour: components.hour ?? 12,
            minute: components.minute ?? 0,
            second: components.second ?? 0,
            of: normalized
        ) ?? recordedAt
    }
}
