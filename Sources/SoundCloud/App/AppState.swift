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

    init() {
        let provider = ClientIDProvider()
        api = SoundCloudAPI(clientIDProvider: provider)
        playerState = AudioPlayerState()
        audioEngine = AudioEngine(playerState: playerState, api: api)
        nowPlayingService = NowPlayingService(playerState: playerState, audioEngine: audioEngine)
        audioEngine.nowPlayingService = nowPlayingService
        authService = AuthService(api: api)
    }
}
