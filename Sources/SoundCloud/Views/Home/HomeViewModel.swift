import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class HomeViewModel {
    var topTracks: [Track] = []
    var trendingTracks: [Track] = []
    var isLoading = false
    var isLoadingMore = false
    var error: String?

    private let api: SoundCloudAPI
    private var topNextHref: String?
    private var trendingNextHref: String?

    init(api: SoundCloudAPI) {
        self.api = api
    }

    func load() async {
        guard topTracks.isEmpty else { return }
        isLoading = true
        error = nil

        do {
            let topResult = try await api.getFeaturedTracks(kind: .top, genre: .allMusic, limit: 20)
            let trendingResult = try await api.getFeaturedTracks(kind: .trending, genre: .allMusic, limit: 20)
            topTracks = topResult.collection
            trendingTracks = trendingResult.collection
            topNextHref = topResult.nextHref
            trendingNextHref = trendingResult.nextHref
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func loadMoreTop() async {
        guard !isLoadingMore, let nextHref = topNextHref else { return }
        isLoadingMore = true
        do {
            let result: PaginatedResponse<Track> = try await api.get(from: nextHref)
            topTracks.append(contentsOf: result.collection)
            topNextHref = result.nextHref
        } catch {}
        isLoadingMore = false
    }
}
