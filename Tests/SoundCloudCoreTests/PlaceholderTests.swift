import Testing
import Foundation
@testable import SoundCloudCore

@Test func trackDecodable() throws {
    let json = #"{"id": 1, "title": "Test"}"#
    let data = json.data(using: .utf8)!
    let track = try JSONDecoder().decode(Track.self, from: data)
    #expect(track.id == 1)
    #expect(track.title == "Test")
}
