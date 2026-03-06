import SwiftUI
import Observation

enum NavigationDestination: Hashable {
    case home
    case search
    case library
    case likes
    case playlist(id: Int)
    case profile(id: Int)
    case track(id: Int)
}

@Observable
final class Router {
    var destination: NavigationDestination = .home
    var searchQuery: String = ""
}
