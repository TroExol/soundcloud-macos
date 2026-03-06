import SwiftUI
import SoundCloudCore

struct SearchView: View {
    let appState: AppState
    @State private var viewModel: SearchViewModel

    init(appState: AppState) {
        self.appState = appState
        _viewModel = State(initialValue: SearchViewModel(api: appState.api))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Theme.textSecondary)
                TextField("Поиск треков, исполнителей...", text: $viewModel.query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 15))
                    .foregroundColor(Theme.textPrimary)
                    .onChange(of: viewModel.query) { viewModel.onQueryChanged() }

                if !viewModel.query.isEmpty {
                    Button { viewModel.query = ""; viewModel.onQueryChanged() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Theme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)
            .background(Theme.cardBackground)
            .cornerRadius(8)
            .padding(16)

            Picker("", selection: $viewModel.selectedTab) {
                ForEach(SearchTab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        switch viewModel.selectedTab {
                        case .tracks:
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
                        case .users:
                            ForEach(viewModel.users) { user in
                                UserRow(user: user) {
                                    appState.router.destination = .profile(id: user.id)
                                }
                            }
                        case .playlists:
                            ForEach(viewModel.playlists) { playlist in
                                PlaylistRow(playlist: playlist) {
                                    appState.router.destination = .playlist(id: playlist.id)
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .background(Theme.background)
    }
}

struct UserRow: View {
    let user: User
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            CachedImage(url: user.avatarURL(size: .large), cornerRadius: 24)
                .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(user.username)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.textPrimary)
                Text("\(user.followersCount ?? 0) подписчиков")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }
}

struct PlaylistRow: View {
    let playlist: Playlist
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            CachedImage(url: playlist.artworkUrl.flatMap { URL(string: $0) })
                .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(playlist.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.textPrimary)
                Text("\(playlist.trackCount ?? 0) треков")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }
}
