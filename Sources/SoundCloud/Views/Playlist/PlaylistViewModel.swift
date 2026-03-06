import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class PlaylistViewModel {
    var playlist: Playlist?
    var isLoading = false
    var error: String?

    private let api: SoundCloudAPI
    private let playlistID: Int

    init(api: SoundCloudAPI, playlistID: Int) {
        self.api = api
        self.playlistID = playlistID
    }

    func load() async {
        isLoading = true
        error = nil
        do {
            playlist = try await api.getPlaylist(id: playlistID)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    var totalDuration: String {
        guard let tracks = playlist?.tracks else { return "" }
        let totalMs = tracks.compactMap(\.duration).reduce(0, +)
        let minutes = totalMs / 1000 / 60
        if minutes >= 60 {
            return "\(minutes / 60) ч \(minutes % 60) мин"
        }
        return "\(minutes) мин"
    }
}
