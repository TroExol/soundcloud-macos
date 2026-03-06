import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class TrackDetailViewModel {
    var track: Track?
    var relatedTracks: [Track] = []
    var waveformSamples: [Float] = []
    var isLoading = false
    var error: String?

    private let api: SoundCloudAPI
    private let trackID: Int

    init(api: SoundCloudAPI, trackID: Int) {
        self.api = api
        self.trackID = trackID
    }

    func load() async {
        isLoading = true
        error = nil
        do {
            track = try await api.getTrack(id: trackID)
            async let related = api.getRelatedTracks(id: trackID, limit: 10)
            async let waveform = loadWaveform()
            relatedTracks = (try? await related.collection) ?? []
            waveformSamples = await waveform
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    private func loadWaveform() async -> [Float] {
        guard let url = track?.waveformURL else { return [] }
        return (try? await WaveformService.shared.getWaveform(url: url)) ?? []
    }
}
