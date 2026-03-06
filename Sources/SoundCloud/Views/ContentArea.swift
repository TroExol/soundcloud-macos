import SwiftUI

struct ContentArea: View {
    let destination: NavigationDestination
    let appState: AppState

    var body: some View {
        switch destination {
        case .home:
            HomeView(appState: appState)
        case .search:
            SearchView(appState: appState)
        case .library:
            LibraryView(appState: appState)
        case .likes:
            LikesView(appState: appState)
        case .playlist(let id):
            Text("Плейлист \(id)")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .profile(let id):
            ProfileView(appState: appState, userID: id)
        case .track(let id):
            Text("Трек \(id)")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
