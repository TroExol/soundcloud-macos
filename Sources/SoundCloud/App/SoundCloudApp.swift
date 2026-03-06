import SwiftUI
import SoundCloudCore

@main
struct SoundCloudApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            MainWindow(appState: appState)
        }
        .defaultSize(width: 1100, height: 700)
        .commands {
            PlaybackCommands(appState: appState)
        }

        MenuBarExtra("SoundCloud", systemImage: "music.note") {
            MenuBarPlayer(playerState: appState.playerState, audioEngine: appState.audioEngine)
        }
        .menuBarExtraStyle(.window)
    }
}

struct PlaybackCommands: Commands {
    let appState: AppState

    var body: some Commands {
        CommandMenu("Воспроизведение") {
            Button("Следующий трек") {
                appState.playerState.skipToNext()
                if let track = appState.playerState.currentTrack {
                    Task { await appState.audioEngine.loadAndPlay(track: track) }
                }
            }
            .keyboardShortcut(.rightArrow, modifiers: .command)

            Button("Предыдущий трек") {
                appState.playerState.skipToPrevious()
                if let track = appState.playerState.currentTrack {
                    Task { await appState.audioEngine.loadAndPlay(track: track) }
                }
            }
            .keyboardShortcut(.leftArrow, modifiers: .command)

            Divider()

            Button("Громче") {
                let newVolume = min(1.0, appState.playerState.volume + 0.1)
                appState.audioEngine.setVolume(newVolume)
            }
            .keyboardShortcut(.upArrow, modifiers: .command)

            Button("Тише") {
                let newVolume = max(0.0, appState.playerState.volume - 0.1)
                appState.audioEngine.setVolume(newVolume)
            }
            .keyboardShortcut(.downArrow, modifiers: .command)

            Divider()

            Button("Лайк") {
                guard appState.authService.isLoggedIn,
                      let trackID = appState.playerState.currentTrack?.id else { return }
                Task { try? await appState.api.likeTrack(id: trackID) }
            }
            .keyboardShortcut("l", modifiers: .command)
        }
    }
}

struct MainWindow: View {
    let appState: AppState
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            NetworkBanner(isConnected: appState.networkMonitor.isConnected)
                .animation(.easeInOut, value: appState.networkMonitor.isConnected)

            NavigationSplitView {
                SidebarView(router: appState.router)
                    .frame(minWidth: 180)
            } detail: {
                ContentArea(destination: appState.router.destination, appState: appState)
            }
            .background(Theme.background)

            Divider()

            PlayerBar(playerState: appState.playerState, audioEngine: appState.audioEngine)
        }
        .preferredColorScheme(.dark)
        .background(Theme.background)
        .onKeyPress(.space) {
            appState.audioEngine.togglePlayPause()
            return .handled
        }
        .onKeyPress(.rightArrow) {
            let newTime = min(appState.playerState.duration, appState.playerState.currentTime + 5)
            let fraction = appState.playerState.duration > 0 ? newTime / appState.playerState.duration : 0
            appState.audioEngine.seek(to: fraction)
            return .handled
        }
        .onKeyPress(.leftArrow) {
            let newTime = max(0, appState.playerState.currentTime - 5)
            let fraction = appState.playerState.duration > 0 ? newTime / appState.playerState.duration : 0
            appState.audioEngine.seek(to: fraction)
            return .handled
        }
        .task {
            await appState.restoreState()
        }
        .onChange(of: appState.playerState.currentTrack?.id) { appState.scheduleSave() }
        .onChange(of: appState.playerState.volume) { appState.scheduleSave() }
        .onChange(of: appState.playerState.shuffleEnabled) { appState.scheduleSave() }
        .onChange(of: appState.playerState.repeatMode) { appState.scheduleSave() }
        .onChange(of: appState.playerState.queue.count) { appState.scheduleSave() }
        .onDisappear { appState.saveState() }
    }
}
