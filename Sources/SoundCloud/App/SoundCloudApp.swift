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
    }
}

struct MainWindow: View {
    let appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            NavigationSplitView {
                SidebarView(router: appState.router)
                    .frame(minWidth: 180)
            } detail: {
                ContentArea(destination: appState.router.destination, appState: appState)
            }
            .background(Theme.background)

            Divider()

            PlayerBarPlaceholder(playerState: appState.playerState)
        }
        .preferredColorScheme(.dark)
        .background(Theme.background)
    }
}

struct PlayerBarPlaceholder: View {
    let playerState: AudioPlayerState

    var body: some View {
        HStack {
            if let track = playerState.currentTrack {
                Text("\(track.title)")
                    .foregroundColor(Theme.textPrimary)
            } else {
                Text("Ничего не воспроизводится")
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
        }
        .padding()
        .frame(height: 72)
        .background(.ultraThinMaterial)
    }
}
