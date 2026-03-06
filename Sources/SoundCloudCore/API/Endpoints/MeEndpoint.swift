import Foundation

extension SoundCloudAPI {
    public func getMe() async throws -> User {
        try await get("/me")
    }

    public func getMyStream(limit: Int = 20) async throws -> PaginatedResponse<Track> {
        try await get("/stream", query: ["limit": "\(limit)"])
    }

    public func likeTrack(id: Int) async throws {
        let _: EmptyResponse = try await get("/me/likes/\(id)")
    }
}

struct EmptyResponse: Codable {}
