import SwiftUI
import SoundCloudCore

struct HomeView: View {
    let appState: AppState
    @State private var viewModel: HomeViewModel

    init(appState: AppState) {
        self.appState = appState
        _viewModel = State(initialValue: HomeViewModel(api: appState.api))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else if let error = viewModel.error {
                    errorView(error)
                } else {
                    trendingSection
                    topChartsSection
                }
            }
            .padding(20)
        }
        .background(Theme.background)
        .task { await viewModel.load() }
    }

    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trending")
                .font(.title2.bold())
                .foregroundColor(Theme.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.trendingTracks) { track in
                        TrackCard(track: track) {
                            playTrack(track, from: viewModel.trendingTracks)
                        }
                    }
                }
            }
        }
    }

    private var topChartsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Charts")
                .font(.title2.bold())
                .foregroundColor(Theme.textPrimary)

            ForEach(Array(viewModel.topTracks.enumerated()), id: \.element.id) { index, track in
                HStack(spacing: 8) {
                    Text("\(index + 1)")
                        .font(.system(size: 14, weight: .bold).monospacedDigit())
                        .foregroundColor(Theme.textSecondary)
                        .frame(width: 24, alignment: .trailing)

                    TrackRow(
                        track: track,
                        onPlay: { playTrack(track, from: viewModel.topTracks) },
                        isPlaying: appState.playerState.currentTrack?.id == track.id
                    )
                }
                .onAppear {
                    if track.id == viewModel.topTracks.last?.id {
                        Task { await viewModel.loadMoreTop() }
                    }
                }
            }

            if viewModel.isLoadingMore {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
    }

    private func playTrack(_ track: Track, from tracks: [Track]) {
        let index = tracks.firstIndex(where: { $0.id == track.id }) ?? 0
        appState.playerState.playTracks(tracks, startingAt: index)
        Task { await appState.audioEngine.loadAndPlay(track: track) }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(Theme.textSecondary)
            Text(message)
                .foregroundColor(Theme.textSecondary)
            Button("Повторить") { Task { await viewModel.load() } }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}
