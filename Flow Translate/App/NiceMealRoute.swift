import SwiftUI

enum NiceMealRoute: Hashable {
    case day(Date)
    case meal(UUID)
}

private struct NiceMealRouteDestinationModifier: ViewModifier {
    @ObservedObject var store: MealLogStore

    func body(content: Content) -> some View {
        content.navigationDestination(for: NiceMealRoute.self) { route in
            switch route {
            case let .day(date):
                MealDayDetailScene(store: store, date: date)

            case let .meal(id):
                MealDetailScene(store: store, mealID: id)
            }
        }
    }
}

extension View {
    func niceMealDestinations(store: MealLogStore) -> some View {
        modifier(NiceMealRouteDestinationModifier(store: store))
    }
}
