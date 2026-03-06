import Foundation

extension SoundCloudAPI {
    public func getMe() async throws -> User {
        try await get("/me")
    }

    public func getMyStream(limit: Int = 20) async throws -> PaginatedResponse<Track> {
        try await get("/stream", query: ["limit": "\(limit)"])
    }

    public func getMyLikes(limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Track> {
        try await get("/me/track_likes", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    public func likeTrack(id: Int) async throws {
        try await put("/me/track_likes/\(id)")
    }

    public func unlikeTrack(id: Int) async throws {
        try await delete("/me/track_likes/\(id)")
    }
}
