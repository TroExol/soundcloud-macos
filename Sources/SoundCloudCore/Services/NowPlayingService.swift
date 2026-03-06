import AppKit
import Foundation
import MediaPlayer

@MainActor
public final class NowPlayingService {
    private let playerState: AudioPlayerState
    private let audioEngine: AudioEngine

    public init(playerState: AudioPlayerState, audioEngine: AudioEngine) {
        self.playerState = playerState
        self.audioEngine = audioEngine
        setupRemoteCommands()
    }

    public func updateNowPlaying() {
        guard let track = playerState.currentTrack else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }

        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyPlaybackDuration: playerState.duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: playerState.currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: playerState.isPlaying ? 1.0 : 0.0
        ]

        if let user = track.user {
            info[MPMediaItemPropertyArtist] = user.username
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info

        if let url = track.artworkURL(size: .t500x500) {
            Task {
                guard let image = await ImageCache.shared.image(for: url) else { return }
                let artwork = Self.makeArtwork(image: image)
                var current = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
                current[MPMediaItemPropertyArtwork] = artwork
                MPNowPlayingInfoCenter.default().nowPlayingInfo = current
            }
        }
    }

    private func setupRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated {
                self?.audioEngine.play()
            }
            return .success
        }

        center.pauseCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated {
                self?.audioEngine.pause()
            }
            return .success
        }

        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated {
                self?.audioEngine.togglePlayPause()
            }
            return .success
        }

        center.nextTrackCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.playerState.skipToNext()
                if let track = self.playerState.currentTrack {
                    Task { await self.audioEngine.loadAndPlay(track: track) }
                }
            }
            return .success
        }

        center.previousTrackCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.playerState.skipToPrevious()
                if let track = self.playerState.currentTrack {
                    Task { await self.audioEngine.loadAndPlay(track: track) }
                }
            }
            return .success
        }

        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let posEvent = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            MainActor.assumeIsolated {
                guard let self else { return }
                let fraction = posEvent.positionTime / self.playerState.duration
                self.audioEngine.seek(to: fraction)
            }
            return .success
        }
    }

    private nonisolated static func makeArtwork(image: NSImage) -> MPMediaItemArtwork {
        MPMediaItemArtwork(boundsSize: image.size) { _ in image }
    }
}
