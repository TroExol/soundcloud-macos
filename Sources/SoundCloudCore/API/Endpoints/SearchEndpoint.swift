import Foundation

extension SoundCloudAPI {
    public func searchTracks(query: String, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Track> {
        try await get("/search/tracks", query: [
            "q": query, "limit": "\(limit)", "offset": "\(offset)"
        ])
    }

    public func searchUsers(query: String, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<User> {
        try await get("/search/users", query: [
            "q": query, "limit": "\(limit)", "offset": "\(offset)"
        ])
    }

    public func searchPlaylists(query: String, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Playlist> {
        try await get("/search/playlists", query: [
            "q": query, "limit": "\(limit)", "offset": "\(offset)"
        ])
    }

    public func searchAll(query: String, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<SearchItem> {
        try await get("/search", query: [
            "q": query, "limit": "\(limit)", "offset": "\(offset)"
        ])
    }
}
