import SwiftUI
import SoundCloudCore

struct TrackCard: View {
    let track: Track
    let onPlay: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CachedImage(url: track.artworkURL(size: .t300x300), cornerRadius: Theme.cornerRadius)
                .frame(width: 160, height: 160)

            Text(track.title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.textPrimary)
                .lineLimit(2)

            if let user = track.user {
                Text(user.username)
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
            }
        }
        .frame(width: 160)
        .contentShape(Rectangle())
        .onTapGesture { onPlay() }
    }
}
