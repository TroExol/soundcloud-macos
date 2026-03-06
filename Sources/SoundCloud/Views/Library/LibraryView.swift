import SwiftUI
import SoundCloudCore

struct LibraryView: View {
    let appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Библиотека")
                .font(.title.bold())
                .foregroundColor(Theme.textPrimary)
                .padding(.horizontal, 20)
                .padding(.top, 20)

            if appState.playerState.history.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.textSecondary)
                    Text("История прослушивания пуста")
                        .foregroundColor(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    Text("Недавно прослушанное")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                        .padding(.horizontal, 20)

                    LazyVStack(spacing: 2) {
                        ForEach(appState.playerState.history.reversed()) { track in
                            TrackRow(
                                track: track,
                                onPlay: {
                                    Task {
                                        let fullTrack = (try? await appState.api.getTrack(id: track.id)) ?? track
                                        appState.playerState.play(track: fullTrack)
                                        await appState.audioEngine.loadAndPlay(track: fullTrack)
                                    }
                                },
                                isPlaying: appState.playerState.currentTrack?.id == track.id
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .background(Theme.background)
    }
}
