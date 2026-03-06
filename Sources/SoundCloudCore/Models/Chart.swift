import Foundation

public struct ChartResponse: Codable, Sendable {
    public let collection: [ChartTrack]
    public var nextHref: String?
    public let genre: String
    public let kind: String

    enum CodingKeys: String, CodingKey {
        case collection, genre, kind
        case nextHref = "next_href"
    }
}

public struct ChartTrack: Codable, Identifiable, Hashable, Sendable {
    public let track: Track
    public var score: Double?

    public var id: Int { track.id }
}
