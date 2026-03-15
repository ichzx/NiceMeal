import Foundation

enum RootTab: String, CaseIterable, Hashable {
    case home
    case history
    case settings

    var systemImage: String {
        switch self {
        case .home:
            return "fork.knife.circle.fill"
        case .history:
            return "clock.arrow.trianglehead.counterclockwise.rotate.90"
        case .settings:
            return "slider.horizontal.3"
        }
    }
}
