import SwiftUI
import SoundCloudCore

struct TrackDetailView: View {
    let appState: AppState
    let trackID: Int
    @State private var viewModel: TrackDetailViewModel

    init(appState: AppState, trackID: Int) {
        self.appState = appState
        self.trackID = trackID
        _viewModel = State(initialValue: TrackDetailViewModel(api: appState.api, trackID: trackID))
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.error {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.textSecondary)
                    Text(error)
                        .foregroundColor(Theme.textSecondary)
                    Button("Повторить") { Task { await viewModel.load() } }
                        .buttonStyle(.plain)
                        .foregroundColor(Theme.accent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let track = viewModel.track {
                trackContent(track)
            }
        }
        .background(Theme.background)
        .task { await viewModel.load() }
    }

    private func trackContent(_ track: Track) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                trackHeader(track)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                WaveformView(
                    samples: viewModel.waveformSamples,
                    progress: appState.playerState.currentTrack?.id == track.id
                        ? appState.playerState.progress : 0,
                    onSeek: { fraction in
                        if appState.playerState.currentTrack?.id == track.id {
                            appState.audioEngine.seek(to: fraction)
                        }
                    }
                )
                .frame(height: 60)
                .padding(.horizontal, 20)

                if let description = track.description, !description.isEmpty {
                    Text(description)
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                        .padding(.horizontal, 20)
                }

                if !viewModel.relatedTracks.isEmpty {
                    Divider().padding(.horizontal, 20)

                    Text("Похожие треки")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                        .padding(.horizontal, 20)

                    LazyVStack(spacing: 2) {
                        ForEach(viewModel.relatedTracks) { related in
                            TrackRow(
                                track: related,
                                onPlay: {
                                    appState.playerState.play(track: related)
                                    Task { await appState.audioEngine.loadAndPlay(track: related) }
                                },
                                isPlaying: appState.playerState.currentTrack?.id == related.id
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.bottom, 20)
        }
    }

    private func trackHeader(_ track: Track) -> some View {
        HStack(alignment: .top, spacing: 20) {
            CachedImage(url: track.artworkURL(size: .t300x300), cornerRadius: 8)
                .frame(width: 200, height: 200)

            VStack(alignment: .leading, spacing: 8) {
                Text(track.title)
                    .font(.title.bold())
                    .foregroundColor(Theme.textPrimary)

                if let user = track.user {
                    Button(user.username) {
                        appState.router.destination = .profile(id: user.id)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.textSecondary)
                }

                HStack(spacing: 12) {
                    if let genre = track.genre, !genre.isEmpty {
                        Text(genre)
                    }
                    Text(track.durationFormatted)
                }
                .font(.system(size: 12))
                .foregroundColor(Theme.textSecondary)

                HStack(spacing: 16) {
                    if let plays = track.playbackCount {
                        Label(formatCount(plays), systemImage: "play.fill")
                    }
                    if let likes = track.likesCount {
                        Label(formatCount(likes), systemImage: "heart.fill")
                    }
                    if let comments = track.commentCount {
                        Label(formatCount(comments), systemImage: "bubble.right.fill")
                    }
                }
                .font(.system(size: 11))
                .foregroundColor(Theme.textSecondary)

                HStack(spacing: 8) {
                    Button {
                        let isCurrentTrack = appState.playerState.currentTrack?.id == track.id
                        if isCurrentTrack {
                            appState.audioEngine.togglePlayPause()
                        } else {
                            appState.playerState.play(track: track)
                            Task { await appState.audioEngine.loadAndPlay(track: track) }
                        }
                    } label: {
                        let isPlaying = appState.playerState.currentTrack?.id == track.id
                            && appState.playerState.isPlaying
                        Label(isPlaying ? "Pause" : "Play",
                              systemImage: isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 13, weight: .medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Theme.accent)
                            .foregroundColor(.white)
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)

                    if appState.authService.isLoggedIn {
                        Button {
                            Task {
                                try? await appState.api.likeTrack(id: track.id)
                            }
                        } label: {
                            Image(systemName: "heart")
                                .font(.system(size: 13))
                                .padding(6)
                                .background(Theme.cardBackground)
                                .foregroundColor(Theme.textPrimary)
                                .cornerRadius(4)
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        appState.playerState.addToQueue(track)
                    } label: {
                        Image(systemName: "text.badge.plus")
                            .font(.system(size: 13))
                            .padding(6)
                            .background(Theme.cardBackground)
                            .foregroundColor(Theme.textPrimary)
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)
            }
        }
    }

    private func formatCount(_ n: Int) -> String {
        if n >= 1_000_000 { return String(format: "%.1fM", Double(n) / 1_000_000) }
        if n >= 1_000 { return String(format: "%.1fK", Double(n) / 1_000) }
        return "\(n)"
    }
}
