import Foundation

public struct Transcoding: Codable, Hashable, Sendable {
    public let url: String
    public var preset: String?
    public var duration: Int?
    public let format: Format

    public struct Format: Codable, Hashable, Sendable {
        public let `protocol`: StreamProtocol
        public let mimeType: String

        enum CodingKeys: String, CodingKey {
            case `protocol`
            case mimeType = "mime_type"
        }
    }
}

public struct StreamProtocol: RawRepresentable, Codable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static let hls = StreamProtocol(rawValue: "hls")
    public static let progressive = StreamProtocol(rawValue: "progressive")
}

public struct Media: Codable, Hashable, Sendable {
    public let transcodings: [Transcoding]
}
