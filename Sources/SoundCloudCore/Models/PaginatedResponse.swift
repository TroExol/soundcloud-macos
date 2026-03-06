import Foundation

public struct PaginatedResponse<T: Codable & Sendable>: Codable, Sendable {
    public let collection: [T]
    public var totalResults: Int?
    public var nextHref: String?

    enum CodingKeys: String, CodingKey {
        case collection
        case totalResults = "total_results"
        case nextHref = "next_href"
    }
}
