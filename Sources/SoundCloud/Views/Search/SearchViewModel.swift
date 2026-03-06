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

        async let tracksResult = api.searchTracks(query: query, limit: 30)
        async let usersResult = api.searchUsers(query: query, limit: 10)
        async let playlistsResult = api.searchPlaylists(query: query, limit: 10)

        tracks = (try? await tracksResult)?.collection ?? []
        users = (try? await usersResult)?.collection ?? []
        playlists = (try? await playlistsResult)?.collection ?? []

        guard !Task.isCancelled else { return }

        if tracks.isEmpty && users.isEmpty && playlists.isEmpty {
            error = "Ничего не найдено"
        }

        isLoading = false
    }
}

enum SearchTab: String, CaseIterable {
    case tracks = "Треки"
    case users = "Исполнители"
    case playlists = "Плейлисты"
}
