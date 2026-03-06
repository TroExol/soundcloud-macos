import SwiftUI

struct ContentArea: View {
    let destination: NavigationDestination
    let appState: AppState

    var body: some View {
        Group {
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
                PlaylistView(appState: appState, playlistID: id)
            case .profile(let id):
                ProfileView(appState: appState, userID: id)
            case .track(let id):
                TrackDetailView(appState: appState, trackID: id)
            }
        }
        .id(destination)
    }
}
