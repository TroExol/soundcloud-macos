import Foundation

extension SoundCloudAPI {
    public func getPlaylist(id: Int) async throws -> Playlist {
        try await get("/playlists/\(id)")
    }
}
