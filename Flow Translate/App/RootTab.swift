import Foundation

enum RootTab: String, Hashable {
    case home
    case history
    case settings
    case addAction

    var systemImage: String {
        switch self {
        case .home:
            return "fork.knife.circle.fill"
        case .history:
            return "clock.arrow.trianglehead.counterclockwise.rotate.90"
        case .settings:
            return "slider.horizontal.3"
        case .addAction:
            return "plus"
        }
    }
}
