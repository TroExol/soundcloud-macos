import Foundation

public struct Track: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let title: String
}
