import Foundation

public struct Transcoding: Codable, Hashable, Sendable {
    public let url: String
    public let preset: String
    public let duration: Int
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

public enum StreamProtocol: String, Codable, Sendable {
    case hls
    case progressive
}

public struct Media: Codable, Hashable, Sendable {
    public let transcodings: [Transcoding]
}
