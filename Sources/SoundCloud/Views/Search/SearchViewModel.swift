import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class SearchViewModel {
    var query: String = ""
    var tracks: [Track] = []
    var users: [User] = []
    var playlists: [Playlist] = []
    var isLoading = false
    var error: String?
    var selectedTab: SearchTab = .tracks

    private let api: SoundCloudAPI
    private var searchTask: Task<Void, Never>?

    init(api: SoundCloudAPI) {
        self.api = api
    }

    func onQueryChanged() {
        searchTask?.cancel()
        guard query.count >= 2 else {
            tracks = []; users = []; playlists = []
            return
        }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 400_000_000) // 400ms debounce
            guard !Task.isCancelled else { return }
            await search()
        }
    }

    private func search() async {
        isLoading = true
        error = nil
        do {
            let tracksResult = try await api.searchTracks(query: query, limit: 30)
            let usersResult = try await api.searchUsers(query: query, limit: 10)
            let playlistsResult = try await api.searchPlaylists(query: query, limit: 10)
            guard !Task.isCancelled else { return }
            tracks = tracksResult.collection
            users = usersResult.collection
            playlists = playlistsResult.collection
        } catch {
            if !Task.isCancelled {
                self.error = error.localizedDescription
            }
        }
        isLoading = false
    }
}

enum SearchTab: String, CaseIterable {
    case tracks = "Треки"
    case users = "Исполнители"
    case playlists = "Плейлисты"
}
