import Foundation

extension SoundCloudAPI {
    public func getUser(id: Int) async throws -> User {
        try await get("/users/\(id)")
    }

    public func getUserTracks(id: Int, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Track> {
        try await get("/users/\(id)/toptracks", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    public func getUserLikes(id: Int, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Track> {
        try await get("/users/\(id)/likes", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    public func getUserPlaylists(id: Int, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Playlist> {
        try await get("/users/\(id)/playlists", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }
}
