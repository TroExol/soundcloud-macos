import Foundation

public struct Waveform: Codable, Sendable {
    public let samples: [Float]

    enum CodingKeys: String, CodingKey {
        case samples
    }
}
