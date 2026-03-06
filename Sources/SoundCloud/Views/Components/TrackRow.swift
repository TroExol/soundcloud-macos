import SwiftUI
import SoundCloudCore

struct TrackRow: View {
    let track: Track
    let onPlay: () -> Void
    var isPlaying = false

    var body: some View {
        HStack(spacing: 12) {
            CachedImage(url: track.artworkURL(size: .large))
                .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(track.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(isPlaying ? Theme.accent : Theme.textPrimary)
                    .lineLimit(1)

                if let user = track.user {
                    Text(user.username)
                        .font(.system(size: 11))
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if let count = track.playbackCount, count > 0 {
                Label("\(formatCount(count))", systemImage: "play.fill")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.textSecondary)
            }

            Text(track.durationFormatted)
                .font(.system(size: 11).monospacedDigit())
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
        .onTapGesture { onPlay() }
        .background(isPlaying ? Theme.accent.opacity(0.1) : .clear)
        .cornerRadius(6)
    }

    private func formatCount(_ n: Int) -> String {
        if n >= 1_000_000 { return String(format: "%.1fM", Double(n) / 1_000_000) }
        if n >= 1_000 { return String(format: "%.1fK", Double(n) / 1_000) }
        return "\(n)"
    }
}
