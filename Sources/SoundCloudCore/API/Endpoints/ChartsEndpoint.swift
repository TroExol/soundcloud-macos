import Foundation

public enum ChartKind: String, Sendable {
    case top
    case trending = "new_and_hot"
}

public enum ChartGenre: String, Sendable {
    case allMusic = "soundcloud:genres:all-music"
    case allAudio = "soundcloud:genres:all-audio"
    case electronic = "soundcloud:genres:electronic"
    case hiphop = "soundcloud:genres:hiphoprap"
    case pop = "soundcloud:genres:pop"
    case rock = "soundcloud:genres:rock"
    case ambient = "soundcloud:genres:ambient"
}

extension SoundCloudAPI {
    public func getCharts(kind: ChartKind = .top, genre: ChartGenre = .allMusic, limit: Int = 20) async throws -> ChartResponse {
        try await get("/charts", query: [
            "kind": kind.rawValue,
            "genre": genre.rawValue,
            "limit": "\(limit)"
        ])
    }
}
