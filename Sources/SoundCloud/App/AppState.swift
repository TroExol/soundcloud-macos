import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class AppState {
    let api: SoundCloudAPI
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine
    let nowPlayingService: NowPlayingService
    let networkMonitor = NetworkMonitor()
    let router = Router()
    let authService: AuthService
    let persistenceService = PersistenceService()

    private var saveTask: Task<Void, Never>?

    init() {
        let provider = ClientIDProvider()
        api = SoundCloudAPI(clientIDProvider: provider)
        playerState = AudioPlayerState()
        audioEngine = AudioEngine(playerState: playerState, api: api)
        nowPlayingService = NowPlayingService(playerState: playerState, audioEngine: audioEngine)
        audioEngine.nowPlayingService = nowPlayingService
        authService = AuthService(api: api)
    }

    func restoreState() async {
        if let history = try? persistenceService.loadHistory() {
            for persisted in history {
                let track = Track(id: persisted.id, title: persisted.title,
                                  duration: persisted.duration,
                                  artworkUrl: persisted.artworkUrl,
                                  user: persisted.userName.map { User(id: 0, username: $0) })
                playerState.history.append(track)
            }
        }

        guard let state = try? persistenceService.loadPlayerState() else { return }

        playerState.volume = state.volume
        playerState.shuffleEnabled = state.shuffleEnabled
        playerState.repeatMode = switch state.repeatMode {
            case "track": .track
            case "queue": .queue
            default: .off
        }
        audioEngine.setVolume(state.volume)

        var tracks: [Track] = []
        for id in state.queueTrackIDs {
            if let track = try? await api.getTrack(id: id) {
                tracks.append(track)
            }
        }

        guard !tracks.isEmpty else { return }
        playerState.queue = tracks
        let safeIndex = min(state.currentIndex, tracks.count - 1)
        playerState.currentIndex = max(0, safeIndex)
        playerState.currentTrack = tracks[max(0, safeIndex)]
    }

    func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            saveState()
        }
    }

    func saveState() {
        let persistedHistory = playerState.history.map { PersistedTrack(from: $0) }
        try? persistenceService.saveHistory(persistedHistory)

        let repeatStr: String = switch playerState.repeatMode {
            case .off: "off"
            case .track: "track"
            case .queue: "queue"
        }
        let state = PersistedPlayerState(
            queueTrackIDs: playerState.queue.map(\.id),
            currentIndex: playerState.currentIndex,
            volume: playerState.volume,
            shuffleEnabled: playerState.shuffleEnabled,
            repeatMode: repeatStr
        )
        try? persistenceService.savePlayerState(state)
    }
}
