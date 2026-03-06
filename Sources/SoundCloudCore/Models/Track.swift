import Foundation

public struct Track: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let title: String
    public var description: String?
    public var duration: Int?
    public var fullDuration: Int?
    public var permalinkURL: String?
    public var artworkUrl: String?
    public var waveformURL: String?
    public var playbackCount: Int?
    public var likesCount: Int?
    public var commentCount: Int?
    public var genre: String?
    public var createdAt: String?
    public var user: User?
    public var media: Media?

    enum CodingKeys: String, CodingKey {
        case id, title, description, duration, genre, user, media
        case fullDuration = "full_duration"
        case permalinkURL = "permalink_url"
        case artworkUrl = "artwork_url"
        case waveformURL = "waveform_url"
        case playbackCount = "playback_count"
        case likesCount = "likes_count"
        case commentCount = "comment_count"
        case createdAt = "created_at"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? "Untitled"
        description = try container.decodeIfPresent(String.self, forKey: .description)
        duration = try container.decodeIfPresent(Int.self, forKey: .duration)
        fullDuration = try container.decodeIfPresent(Int.self, forKey: .fullDuration)
        permalinkURL = try container.decodeIfPresent(String.self, forKey: .permalinkURL)
        artworkUrl = try container.decodeIfPresent(String.self, forKey: .artworkUrl)
        waveformURL = try container.decodeIfPresent(String.self, forKey: .waveformURL)
        playbackCount = try container.decodeIfPresent(Int.self, forKey: .playbackCount)
        likesCount = try container.decodeIfPresent(Int.self, forKey: .likesCount)
        commentCount = try container.decodeIfPresent(Int.self, forKey: .commentCount)
        genre = try container.decodeIfPresent(String.self, forKey: .genre)
        createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
        user = try container.decodeIfPresent(User.self, forKey: .user)
        media = try container.decodeIfPresent(Media.self, forKey: .media)
    }

    public init(id: Int, title: String, duration: Int? = nil, artworkUrl: String? = nil, user: User? = nil) {
        self.id = id
        self.title = title
        self.duration = duration
        self.artworkUrl = artworkUrl
        self.user = user
    }

    public var transcodings: [Transcoding] {
        media?.transcodings ?? []
    }

    public var hlsStreamURL: String? {
        transcodings.first { $0.format.protocol == .hls }?.url
    }

    public var progressiveStreamURL: String? {
        transcodings.first { $0.format.protocol == .progressive }?.url
    }

    public func artworkURL(size: ImageSize) -> URL? {
        guard let artworkUrl else { return nil }
        return URL(string: artworkUrl.replacingOccurrences(of: "-large", with: "-\(size.rawValue)"))
    }

    public var durationFormatted: String {
        guard let duration else { return "0:00" }
        let totalSeconds = duration / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
