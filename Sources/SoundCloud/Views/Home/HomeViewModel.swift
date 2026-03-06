import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class HomeViewModel {
    var topTracks: [ChartTrack] = []
    var trendingTracks: [ChartTrack] = []
    var isLoading = false
    var error: String?

    private let api: SoundCloudAPI

    init(api: SoundCloudAPI) {
        self.api = api
    }

    func load() async {
        guard topTracks.isEmpty else { return }
        isLoading = true
        error = nil

        do {
            let topResult = try await api.getCharts(kind: .top, genre: .allMusic, limit: 20)
            let trendingResult = try await api.getCharts(kind: .trending, genre: .allMusic, limit: 20)
            topTracks = topResult.collection
            trendingTracks = trendingResult.collection
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }
}
