import Foundation

struct MealMutationEvent: Identifiable, Equatable {
    enum Kind {
        case created
        case updated
        case deleted
    }

    let id = UUID()
    let kind: Kind
    let mealID: UUID
    let mealTitle: String
    let date: Date

    var bannerTitle: String {
        switch kind {
        case .created:
            return "Meal added"
        case .updated:
            return "Meal updated"
        case .deleted:
            return "Meal deleted"
        }
    }

    var bannerSystemImage: String {
        switch kind {
        case .created, .updated:
            return "checkmark.circle.fill"
        case .deleted:
            return "trash.circle.fill"
        }
    }
}
