import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class ProfileViewModel {
    var user: User?
    var tracks: [Track] = []
    var playlists: [Playlist] = []
    var isLoading = false
    var selectedTab: ProfileTab = .tracks

    private let api: SoundCloudAPI
    private let userID: Int

    init(api: SoundCloudAPI, userID: Int) {
        self.api = api
        self.userID = userID
    }

    func load() async {
        isLoading = true
        do {
            user = try await api.getUser(id: userID)
        } catch {}
        do {
            tracks = try await api.getUserTracks(id: userID, limit: 30).collection
        } catch {}
        do {
            playlists = try await api.getUserPlaylists(id: userID, limit: 10).collection
        } catch {}
        isLoading = false
    }
}

enum ProfileTab: String, CaseIterable {
    case tracks = "Треки"
    case playlists = "Плейлисты"
}
