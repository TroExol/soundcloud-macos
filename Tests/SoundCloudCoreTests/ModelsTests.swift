import Testing
import Foundation
@testable import SoundCloudCore

@Test func decodeTrack() throws {
    let url = Bundle.module.url(forResource: "track", withExtension: "json", subdirectory: "Fixtures")!
    let data = try Data(contentsOf: url)
    let track = try JSONDecoder.soundcloud.decode(Track.self, from: data)
    #expect(track.id == 123456)
    #expect(track.title == "Test Track")
    #expect(track.duration == 210000)
    #expect(track.user?.username == "TestArtist")
    #expect(track.transcodings.count == 2)
    #expect(track.transcodings[0].format.protocol == .hls)
    #expect(track.hlsStreamURL != nil)
    #expect(track.progressiveStreamURL != nil)
    #expect(track.artworkURL(size: .large) != nil)
}

@Test func decodeUser() throws {
    let url = Bundle.module.url(forResource: "user", withExtension: "json", subdirectory: "Fixtures")!
    let data = try Data(contentsOf: url)
    let user = try JSONDecoder.soundcloud.decode(User.self, from: data)
    #expect(user.id == 789)
    #expect(user.username == "TestArtist")
    #expect(user.followersCount == 500)
    #expect(user.trackCount == 20)
}

@Test func decodePlaylist() throws {
    let url = Bundle.module.url(forResource: "playlist", withExtension: "json", subdirectory: "Fixtures")!
    let data = try Data(contentsOf: url)
    let playlist = try JSONDecoder.soundcloud.decode(Playlist.self, from: data)
    #expect(playlist.id == 555)
    #expect(playlist.title == "Test Playlist")
    #expect(playlist.trackCount == 3)
    #expect(playlist.tracks?.count == 3)
    #expect(playlist.user?.username == "TestArtist")
}

@Test func decodeSearchResult() throws {
    let url = Bundle.module.url(forResource: "search_result", withExtension: "json", subdirectory: "Fixtures")!
    let data = try Data(contentsOf: url)
    let result = try JSONDecoder.soundcloud.decode(PaginatedResponse<Track>.self, from: data)
    #expect(result.collection.count == 1)
    #expect(result.totalResults == 100)
    #expect(result.nextHref != nil)
}
