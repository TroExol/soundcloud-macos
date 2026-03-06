import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class AppState {
    let api: SoundCloudAPI
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine
    let router = Router()

    init() {
        let provider = ClientIDProvider()
        api = SoundCloudAPI(clientIDProvider: provider)
        playerState = AudioPlayerState()
        audioEngine = AudioEngine(playerState: playerState, api: api)
    }
}
