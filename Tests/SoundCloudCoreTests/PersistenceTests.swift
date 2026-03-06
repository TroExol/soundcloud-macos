import Testing
import Foundation
@testable import SoundCloudCore

@Suite struct PersistenceTests {
    let tempDir: URL

    init() throws {
        tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("SoundCloudTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
    }

    @Test func saveAndLoadHistory() throws {
        let service = PersistenceService(directory: tempDir)
        let tracks = [
            PersistedTrack(id: 1, title: "Track A", artworkUrl: nil, userName: "Artist", duration: 180000),
            PersistedTrack(id: 2, title: "Track B", artworkUrl: nil, userName: "Artist", duration: 240000)
        ]
        try service.saveHistory(tracks)
        let loaded = try service.loadHistory()
        #expect(loaded.count == 2)
        #expect(loaded[0].id == 1)
        #expect(loaded[1].title == "Track B")
    }

    @Test func saveAndLoadPlayerState() throws {
        let service = PersistenceService(directory: tempDir)
        let state = PersistedPlayerState(
            queueTrackIDs: [1, 2, 3],
            currentIndex: 1,
            volume: 0.8,
            shuffleEnabled: true,
            repeatMode: "queue"
        )
        try service.savePlayerState(state)
        let loaded = try service.loadPlayerState()
        #expect(loaded != nil)
        #expect(loaded?.queueTrackIDs == [1, 2, 3])
        #expect(loaded?.currentIndex == 1)
        #expect(loaded?.volume == 0.8)
        #expect(loaded?.shuffleEnabled == true)
        #expect(loaded?.repeatMode == "queue")
    }

    @Test func historyLimitedTo100() throws {
        let service = PersistenceService(directory: tempDir)
        let tracks = (1...150).map {
            PersistedTrack(id: $0, title: "Track \($0)", artworkUrl: nil, userName: nil, duration: nil)
        }
        try service.saveHistory(tracks)
        let loaded = try service.loadHistory()
        #expect(loaded.count == 100)
        #expect(loaded.first?.id == 51) // последние 100
    }

    @Test func loadHistoryReturnsEmptyWhenNoFile() throws {
        let service = PersistenceService(directory: tempDir.appendingPathComponent("nonexistent"))
        let loaded = try service.loadHistory()
        #expect(loaded.isEmpty)
    }

    @Test func loadPlayerStateReturnsNilWhenNoFile() throws {
        let service = PersistenceService(directory: tempDir.appendingPathComponent("nonexistent"))
        let loaded = try service.loadPlayerState()
        #expect(loaded == nil)
    }
}
