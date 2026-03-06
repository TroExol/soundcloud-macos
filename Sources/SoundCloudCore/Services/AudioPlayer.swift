import Foundation
import Observation

public enum PlaybackState: Equatable, Sendable {
    case idle
    case loading
    case playing
    case paused
    case error(String)
}

public enum RepeatMode: Sendable {
    case off
    case track
    case queue
}

@Observable
public final class AudioPlayerState {
    public var state: PlaybackState = .idle
    public var currentTrack: Track?
    public var queue: [Track] = []
    public var currentIndex: Int = -1
    public var shuffleEnabled = false
    public var repeatMode: RepeatMode = .off
    public var currentTime: Double = 0
    public var duration: Double = 0
    public var volume: Float = 0.7
    public var history: [Track] = []

    private var originalQueue: [Track] = []

    public init() {}

    public var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }

    public var isPlaying: Bool {
        state == .playing
    }

    public func play(track: Track) {
        if !queue.contains(where: { $0.id == track.id }) {
            queue.insert(track, at: max(0, currentIndex + 1))
        }
        if let idx = queue.firstIndex(where: { $0.id == track.id }) {
            currentIndex = idx
        }
        currentTrack = track
        state = .loading
        currentTime = 0
        history.removeAll { $0.id == track.id }
        history.append(track)
    }

    public func playTracks(_ tracks: [Track], startingAt index: Int = 0) {
        queue = tracks
        originalQueue = tracks
        let safeIndex = min(index, tracks.count - 1)
        currentIndex = safeIndex
        currentTrack = tracks[safeIndex]
        state = .loading
        currentTime = 0
        history.append(tracks[safeIndex])
    }

    public func addToQueue(_ track: Track) {
        queue.append(track)
        originalQueue.append(track)
    }

    public func removeFromQueue(at index: Int) {
        guard queue.indices.contains(index) else { return }
        queue.remove(at: index)
        if index < currentIndex {
            currentIndex -= 1
        }
    }

    public func skipToNext() {
        guard !queue.isEmpty else { return }
        if repeatMode == .track {
            currentTime = 0
            state = .loading
            return
        }
        let nextIndex = currentIndex + 1
        if nextIndex < queue.count {
            currentIndex = nextIndex
            currentTrack = queue[nextIndex]
            state = .loading
            currentTime = 0
            history.removeAll { $0.id == queue[nextIndex].id }
            history.append(queue[nextIndex])
        } else if repeatMode == .queue {
            currentIndex = 0
            currentTrack = queue[0]
            state = .loading
            currentTime = 0
            history.removeAll { $0.id == queue[0].id }
            history.append(queue[0])
        }
    }

    public func skipToPrevious() {
        if currentTime > 3 {
            currentTime = 0
            return
        }
        let prevIndex = currentIndex - 1
        if prevIndex >= 0 {
            currentIndex = prevIndex
            currentTrack = queue[prevIndex]
            state = .loading
            currentTime = 0
        }
    }

    public func togglePlayPause() {
        switch state {
        case .playing: state = .paused
        case .paused: state = .playing
        default: break
        }
    }

    public func seek(to time: Double) {
        currentTime = time
    }

    public func seekToFraction(_ fraction: Double) {
        currentTime = fraction * duration
    }

    public func applyShuffle() {
        guard shuffleEnabled, queue.count > 1 else { return }
        let current = currentTrack
        var rest = queue.filter { $0.id != current?.id }
        rest.shuffle()
        if let current {
            queue = [current] + rest
            currentIndex = 0
        } else {
            queue = rest
        }
    }

    public func restoreOrder() {
        let currentID = currentTrack?.id
        queue = originalQueue
        if let currentID, let idx = queue.firstIndex(where: { $0.id == currentID }) {
            currentIndex = idx
        }
    }

    public func clearQueue() {
        queue.removeAll()
        originalQueue.removeAll()
        currentTrack = nil
        currentIndex = -1
        state = .idle
        currentTime = 0
        duration = 0
    }
}
