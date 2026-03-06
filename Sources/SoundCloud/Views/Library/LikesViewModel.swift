import Foundation
import Observation
import SoundCloudCore

@MainActor
@Observable
final class LikesViewModel {
    var tracks: [Track] = []
    var isLoading = false
    var isLoadingMore = false
    var hasMore = true
    var error: String?

    private let api: SoundCloudAPI
    private var offset = 0
    private let limit = 20

    init(api: SoundCloudAPI) {
        self.api = api
    }

    func load() async {
        isLoading = true
        error = nil
        offset = 0
        do {
            let response = try await api.getMyLikes(limit: limit, offset: 0)
            tracks = response.collection
            offset = tracks.count
            hasMore = response.nextHref != nil
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func loadMore() async {
        guard !isLoadingMore, hasMore else { return }
        isLoadingMore = true
        do {
            let response = try await api.getMyLikes(limit: limit, offset: offset)
            tracks.append(contentsOf: response.collection)
            offset = tracks.count
            hasMore = response.nextHref != nil
        } catch {}
        isLoadingMore = false
    }

    func unlike(trackID: Int) async {
        do {
            try await api.unlikeTrack(id: trackID)
            tracks.removeAll { $0.id == trackID }
        } catch {}
    }
}
