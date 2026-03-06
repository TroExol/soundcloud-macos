import Testing
import Foundation
@testable import SoundCloudCore

@Suite struct AudioPlayerTests {
    @Test func playerInitialState() {
        let player = AudioPlayerState()
        #expect(player.state == .idle)
        #expect(player.currentTrack == nil)
        #expect(player.queue.isEmpty)
        #expect(player.shuffleEnabled == false)
        #expect(player.repeatMode == .off)
    }

    @Test func addToQueue() {
        let player = AudioPlayerState()
        let track = Track(id: 1, title: "Test")
        player.addToQueue(track)
        #expect(player.queue.count == 1)
    }

    @Test func playTrackSetsState() {
        let player = AudioPlayerState()
        let track = Track(id: 1, title: "Test")
        player.play(track: track)
        #expect(player.currentTrack?.id == 1)
        #expect(player.state == .loading)
    }

    @Test func skipToNext() {
        let player = AudioPlayerState()
        player.play(track: Track(id: 1, title: "A"))
        player.addToQueue(Track(id: 2, title: "B"))
        player.addToQueue(Track(id: 3, title: "C"))
        player.skipToNext()
        #expect(player.currentTrack?.id == 2)
    }

    @Test func skipToPrevious() {
        let player = AudioPlayerState()
        player.play(track: Track(id: 1, title: "A"))
        player.addToQueue(Track(id: 2, title: "B"))
        player.skipToNext()
        player.skipToPrevious()
        #expect(player.currentTrack?.id == 1)
    }

    @Test func shuffleQueue() {
        let player = AudioPlayerState()
        for i in 1...20 {
            player.addToQueue(Track(id: i, title: "Track \(i)"))
        }
        player.play(track: player.queue.first!)
        player.shuffleEnabled = true
        player.applyShuffle()
        let ids = player.queue.map(\.id)
        let sorted = ids.sorted()
        #expect(ids != sorted)
    }

    @Test func repeatTrack() {
        let player = AudioPlayerState()
        player.play(track: Track(id: 1, title: "A"))
        player.addToQueue(Track(id: 2, title: "B"))
        player.repeatMode = .track
        player.skipToNext()
        #expect(player.currentTrack?.id == 1)
    }

    @Test func repeatQueue() {
        let player = AudioPlayerState()
        player.addToQueue(Track(id: 1, title: "A"))
        player.addToQueue(Track(id: 2, title: "B"))
        player.play(track: player.queue.first!)
        player.repeatMode = .queue
        player.skipToNext() // -> B
        player.skipToNext() // -> A (обратно в начало)
        #expect(player.currentTrack?.id == 1)
    }

    @Test func playTrackWithQueue() {
        let player = AudioPlayerState()
        let tracks = (1...5).map { Track(id: $0, title: "Track \($0)") }
        player.playTracks(tracks, startingAt: 2)
        #expect(player.currentTrack?.id == 3) // index 2
        #expect(player.queue.count == 5)
    }
}
