import SwiftUI
import SoundCloudCore

struct ProfileView: View {
    let appState: AppState
    let userID: Int
    @State private var viewModel: ProfileViewModel

    init(appState: AppState, userID: Int) {
        self.appState = appState
        self.userID = userID
        _viewModel = State(initialValue: ProfileViewModel(api: appState.api, userID: userID))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if viewModel.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 200)
                } else if let user = viewModel.user {
                    profileHeader(user)

                    Picker("", selection: $viewModel.selectedTab) {
                        ForEach(ProfileTab.allCases, id: \.self) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)

                    switch viewModel.selectedTab {
                    case .tracks:
                        LazyVStack(spacing: 2) {
                            ForEach(viewModel.tracks) { track in
                                TrackRow(
                                    track: track,
                                    onPlay: {
                                        let idx = viewModel.tracks.firstIndex(where: { $0.id == track.id }) ?? 0
                                        appState.playerState.playTracks(viewModel.tracks, startingAt: idx)
                                        Task { await appState.audioEngine.loadAndPlay(track: track) }
                                    },
                                    isPlaying: appState.playerState.currentTrack?.id == track.id
                                )
                            }
                        }
                        .padding(.horizontal, 16)

                    case .playlists:
                        LazyVStack(spacing: 2) {
                            ForEach(viewModel.playlists) { playlist in
                                PlaylistRow(playlist: playlist) {
                                    appState.router.destination = .playlist(id: playlist.id)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
            }
        }
        .background(Theme.background)
        .task { await viewModel.load() }
    }

    private func profileHeader(_ user: User) -> some View {
        VStack(spacing: 12) {
            CachedImage(url: user.avatarURL(size: .t500x500), cornerRadius: 75)
                .frame(width: 150, height: 150)

            Text(user.username)
                .font(.title.bold())
                .foregroundColor(Theme.textPrimary)

            HStack(spacing: 24) {
                stat(value: user.followersCount ?? 0, label: "подписчиков")
                stat(value: user.trackCount ?? 0, label: "треков")
                stat(value: user.playlistCount ?? 0, label: "плейлистов")
            }
        }
        .padding(24)
    }

    private func stat(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Theme.textSecondary)
        }
    }

}
