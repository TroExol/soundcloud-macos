import SwiftUI
import SoundCloudCore

struct PlayerBar: View {
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine
    @State private var waveformSamples: [Float] = []
    @State private var showQueue = false

    var body: some View {
        VStack(spacing: 0) {
            WaveformView(
                samples: waveformSamples,
                progress: playerState.progress,
                onSeek: { fraction in audioEngine.seek(to: fraction) }
            )
            .frame(height: 32)
            .padding(.horizontal, 16)

            HStack(spacing: 16) {
                trackInfo
                Spacer()
                playbackControls
                Spacer()
                rightControls
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .frame(height: 80)
        .background(.ultraThinMaterial)
        .task(id: playerState.currentTrack?.id) {
            await loadWaveform()
        }
        .popover(isPresented: $showQueue) {
            QueueView(playerState: playerState, audioEngine: audioEngine)
                .frame(width: 320, height: 400)
        }
    }

    private var trackInfo: some View {
        HStack(spacing: 10) {
            if let track = playerState.currentTrack {
                CachedImage(url: track.artworkURL(size: .large), cornerRadius: 4)
                    .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(1)
                    if let user = track.user {
                        Text(user.username)
                            .font(.system(size: 11))
                            .foregroundColor(Theme.textSecondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: 200, alignment: .leading)
            }
        }
    }

    private var playbackControls: some View {
        HStack(spacing: 12) {
            Button { toggleShuffle() } label: {
                Image(systemName: "shuffle")
                    .foregroundColor(playerState.shuffleEnabled ? Theme.accent : Theme.textSecondary)
            }
            .buttonStyle(.plain)

            Button { skipPrevious() } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.textPrimary)
            }
            .buttonStyle(.plain)

            Button { togglePlay() } label: {
                Image(systemName: playerState.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(Theme.textPrimary)
            }
            .buttonStyle(.plain)

            Button { skipNext() } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.textPrimary)
            }
            .buttonStyle(.plain)

            Button { cycleRepeat() } label: {
                Image(systemName: playerState.repeatMode == .track ? "repeat.1" : "repeat")
                    .foregroundColor(playerState.repeatMode != .off ? Theme.accent : Theme.textSecondary)
            }
            .buttonStyle(.plain)
        }
    }

    private var rightControls: some View {
        HStack(spacing: 12) {
            Text(formatTime(playerState.currentTime))
                .font(.system(size: 11).monospacedDigit())
                .foregroundColor(Theme.textSecondary)
            Text("/")
                .font(.system(size: 11))
                .foregroundColor(Theme.textSecondary.opacity(0.5))
            Text(formatTime(playerState.duration))
                .font(.system(size: 11).monospacedDigit())
                .foregroundColor(Theme.textSecondary)

            HStack(spacing: 4) {
                Image(systemName: playerState.volume == 0 ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.textSecondary)
                Slider(value: Binding(
                    get: { Double(playerState.volume) },
                    set: { audioEngine.setVolume(Float($0)) }
                ), in: 0...1)
                .frame(width: 80)
                .tint(Theme.accent)
            }

            Button { showQueue.toggle() } label: {
                Image(systemName: "list.bullet")
                    .foregroundColor(Theme.textSecondary)
            }
            .buttonStyle(.plain)
        }
    }

    private func togglePlay() {
        audioEngine.togglePlayPause()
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

    private func toggleShuffle() {
        playerState.shuffleEnabled.toggle()
        if playerState.shuffleEnabled {
            playerState.applyShuffle()
        } else {
            playerState.restoreOrder()
        }
    }

    private func cycleRepeat() {
        switch playerState.repeatMode {
        case .off: playerState.repeatMode = .queue
        case .queue: playerState.repeatMode = .track
        case .track: playerState.repeatMode = .off
        }
    }

    private func loadWaveform() async {
        guard let url = playerState.currentTrack?.waveformURL else {
            waveformSamples = []
            return
        }
        waveformSamples = (try? await WaveformService.shared.getWaveform(url: url)) ?? []
    }

    private func formatTime(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}
