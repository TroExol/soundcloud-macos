import Foundation

public enum ChartKind: String, Sendable {
    case top
    case trending
    case newAndHot = "new_and_hot"
}

public enum ChartGenre: String, Sendable {
    case allMusic = "all-music"
    case allAudio = "all-audio"
    case electronic = "electronic"
    case hiphop = "hiphoprap"
    case pop = "pop"
    case rock = "rock"
    case ambient = "ambient"
}

extension SoundCloudAPI {
    public func getFeaturedTracks(kind: ChartKind = .top, genre: ChartGenre = .allMusic, limit: Int = 20) async throws -> PaginatedResponse<Track> {
        try await get("/featured_tracks/\(kind.rawValue)/\(genre.rawValue)", query: [
            "limit": "\(limit)"
        ])
    }
}
