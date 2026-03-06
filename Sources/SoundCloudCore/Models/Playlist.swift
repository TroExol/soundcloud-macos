import Foundation

public struct Playlist: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let title: String
    public var description: String?
    public var duration: Int?
    public var permalinkURL: String?
    public var artworkUrl: String?
    public var trackCount: Int?
    public var likesCount: Int?
    public var user: User?
    public var tracks: [Track]?

    enum CodingKeys: String, CodingKey {
        case id, title, description, duration, user, tracks
        case permalinkURL = "permalink_url"
        case artworkUrl = "artwork_url"
        case trackCount = "track_count"
        case likesCount = "likes_count"
    }
}
