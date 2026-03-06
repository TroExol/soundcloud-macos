import SwiftUI
import SoundCloudCore

struct LikesView: View {
    let appState: AppState
    @State private var viewModel: LikesViewModel?
    @State private var showLogin = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Лайки")
                    .font(.title.bold())
                    .foregroundColor(Theme.textPrimary)

                Spacer()

                if appState.authService.isLoggedIn {
                    Button {
                        Task { await viewModel?.load() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(Theme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            if !appState.authService.isLoggedIn {
                VStack(spacing: 12) {
                    Image(systemName: "heart.slash")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.textSecondary)
                    Text("Для просмотра лайков необходима авторизация")
                        .foregroundColor(Theme.textSecondary)
                    Button("Войти") { showLogin = true }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 8)
                        .background(Theme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let viewModel {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.error {
                    VStack(spacing: 8) {
                        Text(error).foregroundColor(Theme.textSecondary)
                        Button("Повторить") { Task { await viewModel.load() } }
                            .buttonStyle(.plain)
                            .foregroundColor(Theme.accent)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.tracks.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "heart")
                            .font(.system(size: 40))
                            .foregroundColor(Theme.textSecondary)
                        Text("Нет лайков")
                            .foregroundColor(Theme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(viewModel.tracks) { track in
                                HStack {
                                    TrackRow(
                                        track: track,
                                        onPlay: {
                                            let idx = viewModel.tracks.firstIndex(where: { $0.id == track.id }) ?? 0
                                            appState.playerState.playTracks(viewModel.tracks, startingAt: idx)
                                            Task { await appState.audioEngine.loadAndPlay(track: track) }
                                        },
                                        isPlaying: appState.playerState.currentTrack?.id == track.id
                                    )

                                    Button {
                                        Task { await viewModel.unlike(trackID: track.id) }
                                    } label: {
                                        Image(systemName: "heart.fill")
                                            .foregroundColor(Theme.accent)
                                            .font(.system(size: 14))
                                    }
                                    .buttonStyle(.plain)
                                    .padding(.trailing, 8)
                                }
                            }

                            if viewModel.hasMore {
                                Button("Загрузить ещё") {
                                    Task { await viewModel.loadMore() }
                                }
                                .buttonStyle(.plain)
                                .foregroundColor(Theme.accent)
                                .padding()
                                .onAppear { Task { await viewModel.loadMore() } }
                            }

                            if viewModel.isLoadingMore {
                                ProgressView().padding()
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
        }
        .background(Theme.background)
        .sheet(isPresented: $showLogin) {
            LoginView(authService: appState.authService)
        }
        .onChange(of: appState.authService.isLoggedIn) { _, isLoggedIn in
            if isLoggedIn {
                viewModel = LikesViewModel(api: appState.api)
                Task { await viewModel?.load() }
            } else {
                viewModel = nil
            }
        }
        .onAppear {
            if appState.authService.isLoggedIn && viewModel == nil {
                viewModel = LikesViewModel(api: appState.api)
                Task { await viewModel?.load() }
            }
        }
    }
}
