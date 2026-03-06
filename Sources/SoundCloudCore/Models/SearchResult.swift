import Foundation

public enum SearchItem: Codable, Identifiable, Hashable, Sendable {
    case track(Track)
    case user(User)
    case playlist(Playlist)

    public var id: String {
        switch self {
        case .track(let t): "track-\(t.id)"
        case .user(let u): "user-\(u.id)"
        case .playlist(let p): "playlist-\(p.id)"
        }
    }

    private enum CodingKeys: String, CodingKey { case kind }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decodeIfPresent(String.self, forKey: .kind) ?? "track"
        switch kind {
        case "user": self = .user(try User(from: decoder))
        case "playlist": self = .playlist(try Playlist(from: decoder))
        default: self = .track(try Track(from: decoder))
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .track(let t): try t.encode(to: encoder)
        case .user(let u): try u.encode(to: encoder)
        case .playlist(let p): try p.encode(to: encoder)
        }
    }
}
