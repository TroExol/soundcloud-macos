import SwiftUI
import SoundCloudCore

struct PlaylistView: View {
    let appState: AppState
    let playlistID: Int
    @State private var viewModel: PlaylistViewModel

    init(appState: AppState, playlistID: Int) {
        self.appState = appState
        self.playlistID = playlistID
        _viewModel = State(initialValue: PlaylistViewModel(api: appState.api, playlistID: playlistID))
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
            } else if let playlist = viewModel.playlist {
                playlistContent(playlist)
            }
        }
        .background(Theme.background)
        .task(id: playlistID) { await viewModel.load() }
        .onAppear {
            if viewModel.playlist == nil && !viewModel.isLoading {
                Task { await viewModel.load() }
            }
        }
    }

    private func playlistContent(_ playlist: Playlist) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                playlistHeader(playlist)
                    .padding(20)

                if let tracks = playlist.tracks, !tracks.isEmpty {
                    Divider().padding(.horizontal, 20)

                    LazyVStack(spacing: 2) {
                        ForEach(Array(tracks.enumerated()), id: \.element.id) { index, track in
                            TrackRow(
                                track: track,
                                onPlay: {
                                    appState.playerState.playTracks(tracks, startingAt: index)
                                    Task { await appState.audioEngine.loadAndPlay(track: track) }
                                },
                                isPlaying: appState.playerState.currentTrack?.id == track.id
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
        }
    }

    private func playlistHeader(_ playlist: Playlist) -> some View {
        HStack(alignment: .top, spacing: 20) {
            CachedImage(url: playlist.artworkUrl.flatMap { URL(string: $0) }, cornerRadius: 8)
                .frame(width: 160, height: 160)

            VStack(alignment: .leading, spacing: 8) {
                Text(playlist.title)
                    .font(.title.bold())
                    .foregroundColor(Theme.textPrimary)

                if let user = playlist.user {
                    Button(user.username) {
                        appState.router.destination = .profile(id: user.id)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.textSecondary)
                }

                HStack(spacing: 8) {
                    if let count = playlist.trackCount {
                        Text("\(count) треков")
                    }
                    if !viewModel.totalDuration.isEmpty {
                        Text("·")
                        Text(viewModel.totalDuration)
                    }
                }
                .font(.system(size: 12))
                .foregroundColor(Theme.textSecondary)

                HStack(spacing: 8) {
                    Button {
                        if let tracks = playlist.tracks, !tracks.isEmpty {
                            appState.playerState.playTracks(tracks)
                            Task { await appState.audioEngine.loadAndPlay(track: tracks[0]) }
                        }
                    } label: {
                        Label("Play All", systemImage: "play.fill")
                            .font(.system(size: 13, weight: .medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Theme.accent)
                            .foregroundColor(.white)
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)

                    Button {
                        if let tracks = playlist.tracks {
                            for track in tracks {
                                appState.playerState.addToQueue(track)
                            }
                        }
                    } label: {
                        Label("В очередь", systemImage: "text.badge.plus")
                            .font(.system(size: 13, weight: .medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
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
}
