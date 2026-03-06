import SwiftUI
import SoundCloudCore

struct MenuBarPlayer: View {
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine

    var body: some View {
        VStack(spacing: 12) {
            if let track = playerState.currentTrack {
                HStack(spacing: 10) {
                    CachedImage(url: track.artworkURL(size: .large), cornerRadius: 4)
                        .frame(width: 40, height: 40)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(track.title)
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                        if let user = track.user {
                            Text(user.username)
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                    Spacer()
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.3))
                        Capsule()
                            .fill(Theme.accent)
                            .frame(width: geo.size.width * playerState.progress)
                    }
                }
                .frame(height: 3)

                HStack(spacing: 20) {
                    Button { skipPrevious() } label: {
                        Image(systemName: "backward.fill")
                    }
                    .buttonStyle(.plain)

                    Button { audioEngine.togglePlayPause() } label: {
                        Image(systemName: playerState.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 18))
                    }
                    .buttonStyle(.plain)

                    Button { skipNext() } label: {
                        Image(systemName: "forward.fill")
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Text("Ничего не воспроизводится")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding(12)
        .frame(width: 250)
    }

    private func skipNext() {
        playerState.skipToNext()
        if let track = playerState.currentTrack {
            Task { await audioEngine.loadAndPlay(track: track) }
        }
    }

    private func skipPrevious() {
        playerState.skipToPrevious()
        if let track = playerState.currentTrack {
            Task { await audioEngine.loadAndPlay(track: track) }
        }
    }
}
