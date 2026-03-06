import Foundation

extension SoundCloudAPI {
    public func getTrack(id: Int) async throws -> Track {
        try await get("/tracks/\(id)")
    }

    public func getRelatedTracks(id: Int, limit: Int = 10) async throws -> PaginatedResponse<Track> {
        try await get("/tracks/\(id)/related", query: ["limit": "\(limit)"])
    }
}
