import Foundation

public struct PersistedTrack: Codable, Sendable {
    public let id: Int
    public let title: String
    public let artworkUrl: String?
    public let userName: String?
    public let duration: Int?

    public init(id: Int, title: String, artworkUrl: String?, userName: String?, duration: Int?) {
        self.id = id
        self.title = title
        self.artworkUrl = artworkUrl
        self.userName = userName
        self.duration = duration
    }

    public init(from track: Track) {
        self.id = track.id
        self.title = track.title
        self.artworkUrl = track.artworkUrl
        self.userName = track.user?.username
        self.duration = track.duration
    }
}

public struct PersistedPlayerState: Codable, Sendable {
    public let queueTrackIDs: [Int]
    public let currentIndex: Int
    public let volume: Float
    public let shuffleEnabled: Bool
    public let repeatMode: String

    public init(queueTrackIDs: [Int], currentIndex: Int, volume: Float, shuffleEnabled: Bool, repeatMode: String) {
        self.queueTrackIDs = queueTrackIDs
        self.currentIndex = currentIndex
        self.volume = volume
        self.shuffleEnabled = shuffleEnabled
        self.repeatMode = repeatMode
    }
}

public final class PersistenceService: Sendable {
    private let directory: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private static let historyLimit = 100

    public init(directory: URL? = nil) {
        if let directory {
            self.directory = directory
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            self.directory = appSupport.appendingPathComponent("SoundCloud")
        }
    }

    private var historyURL: URL { directory.appendingPathComponent("history.json") }
    private var playerStateURL: URL { directory.appendingPathComponent("player_state.json") }

    private func ensureDirectory() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    // MARK: - History

    public func saveHistory(_ tracks: [PersistedTrack]) throws {
        try ensureDirectory()
        let limited = Array(tracks.suffix(Self.historyLimit))
        let data = try encoder.encode(limited)
        try data.write(to: historyURL, options: .atomic)
    }

    public func loadHistory() throws -> [PersistedTrack] {
        guard FileManager.default.fileExists(atPath: historyURL.path) else { return [] }
        let data = try Data(contentsOf: historyURL)
        return try decoder.decode([PersistedTrack].self, from: data)
    }

    // MARK: - Player State

    public func savePlayerState(_ state: PersistedPlayerState) throws {
        try ensureDirectory()
        let data = try encoder.encode(state)
        try data.write(to: playerStateURL, options: .atomic)
    }

    public func loadPlayerState() throws -> PersistedPlayerState? {
        guard FileManager.default.fileExists(atPath: playerStateURL.path) else { return nil }
        let data = try Data(contentsOf: playerStateURL)
        return try decoder.decode(PersistedPlayerState.self, from: data)
    }
}
