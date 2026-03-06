import Foundation

public struct User: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let username: String
    public var fullName: String?
    public var description: String?
    public var permalinkURL: String?
    public var avatarURL: String?
    public var followersCount: Int?
    public var followingsCount: Int?
    public var trackCount: Int?
    public var playlistCount: Int?
    public var likesCount: Int?

    enum CodingKeys: String, CodingKey {
        case id, username, description
        case fullName = "full_name"
        case permalinkURL = "permalink_url"
        case avatarURL = "avatar_url"
        case followersCount = "followers_count"
        case followingsCount = "followings_count"
        case trackCount = "track_count"
        case playlistCount = "playlist_count"
        case likesCount = "likes_count"
    }

    public init(id: Int, username: String) {
        self.id = id
        self.username = username
    }

    public func avatarURL(size: ImageSize) -> URL? {
        guard let avatarURL else { return nil }
        return URL(string: avatarURL.replacingOccurrences(of: "-large", with: "-\(size.rawValue)"))
    }
}

public enum ImageSize: String, Sendable {
    case small = "small"
    case badge = "badge"
    case large = "large"
    case t300x300 = "t300x300"
    case t500x500 = "t500x500"
    case original = "original"
}
