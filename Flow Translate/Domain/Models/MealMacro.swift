import SwiftUI

enum MacroKind: String, CaseIterable, Identifiable, Hashable {
    case carbs
    case fat
    case protein

    var id: String { rawValue }

    var title: String {
        switch self {
        case .carbs:
            return "Carbs"
        case .fat:
            return "Fat"
        case .protein:
            return "Protein"
        }
    }

    var color: Color {
        switch self {
        case .carbs:
            return NiceMealColor.macroCarbs
        case .fat:
            return NiceMealColor.macroFat
        case .protein:
            return NiceMealColor.macroProtein
        }
    }
}

struct MealMacro: Identifiable, Hashable {
    let id: UUID
    let kind: MacroKind
    let grams: Int
    let share: CGFloat

    init(id: UUID = UUID(), kind: MacroKind, grams: Int, share: CGFloat) {
        self.id = id
        self.kind = kind
        self.grams = grams
        self.share = share
    }
}
