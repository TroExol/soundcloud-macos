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

        MenuBarExtra("SoundCloud", systemImage: "music.note") {
            MenuBarPlayer(playerState: appState.playerState, audioEngine: appState.audioEngine)
        }
        .menuBarExtraStyle(.window)
    }
}

struct MainWindow: View {
    let appState: AppState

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
    }
}
