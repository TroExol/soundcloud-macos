import SwiftUI
import SoundCloudCore

struct QueueView: View {
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Очередь")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
                .padding(12)

            Divider()

            if playerState.queue.isEmpty {
                Text("Очередь пуста")
                    .foregroundColor(Theme.textSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(Array(playerState.queue.enumerated()), id: \.element.id) { index, track in
                            TrackRow(
                                track: track,
                                onPlay: {
                                    playerState.currentIndex = index
                                    playerState.currentTrack = track
                                    Task { await audioEngine.loadAndPlay(track: track) }
                                },
                                isPlaying: playerState.currentTrack?.id == track.id
                            )
                        }
                    }
                    .padding(8)
                }
            }
        }
        .background(Theme.cardBackground)
    }
}
