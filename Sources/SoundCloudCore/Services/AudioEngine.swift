@preconcurrency import AVFoundation
import Observation

@MainActor
@Observable
public final class AudioEngine {
    @ObservationIgnored private var player = AVPlayer()
    @ObservationIgnored private var timeObserver: Any?
    private let playerState: AudioPlayerState
    private let api: SoundCloudAPI
    public var nowPlayingService: NowPlayingService?

    public init(playerState: AudioPlayerState, api: SoundCloudAPI) {
        self.playerState = playerState
        self.api = api
        setupTimeObserver()
        setupEndOfTrackObserver()
    }

    public func loadAndPlay(track: Track) async {
        playerState.state = .loading
        do {
            let url = try await resolveStreamURL(for: track)
            let item = AVPlayerItem(url: url)
            player.replaceCurrentItem(with: item)
            player.volume = playerState.volume
            player.play()
            playerState.state = .playing
            let asset = item.asset
            if let dur = try? await asset.load(.duration) {
                playerState.duration = CMTimeGetSeconds(dur)
            }
            nowPlayingService?.updateNowPlaying()
        } catch {
            playerState.state = .error(error.localizedDescription)
        }
    }

    public func play() {
        player.play()
        playerState.state = .playing
        nowPlayingService?.updateNowPlaying()
    }

    public func pause() {
        player.pause()
        playerState.state = .paused
        nowPlayingService?.updateNowPlaying()
    }

    public func togglePlayPause() {
        if playerState.isPlaying {
            pause()
        } else {
            play()
        }
    }

    public func seek(to fraction: Double) {
        let time = CMTime(seconds: fraction * playerState.duration, preferredTimescale: 600)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
        playerState.currentTime = fraction * playerState.duration
    }

    public func setVolume(_ volume: Float) {
        player.volume = volume
        playerState.volume = volume
    }

    private func resolveStreamURL(for track: Track) async throws -> URL {
        if let hlsURL = track.hlsStreamURL {
            return try await api.getStreamURL(from: hlsURL)
        } else if let progressiveURL = track.progressiveStreamURL {
            return try await api.getStreamURL(from: progressiveURL)
        }
        throw APIError.invalidURL
    }

    private func setupTimeObserver() {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            MainActor.assumeIsolated {
                self?.playerState.currentTime = CMTimeGetSeconds(time)
            }
        }
    }

    private func setupEndOfTrackObserver() {
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.handleTrackEnd()
            }
        }
    }

    private func handleTrackEnd() {
        playerState.skipToNext()
        if let track = playerState.currentTrack {
            Task { await loadAndPlay(track: track) }
        }
    }
}
