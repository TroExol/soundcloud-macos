import SwiftUI
import SoundCloudCore

struct CachedImage: View {
    let url: URL?
    var cornerRadius: CGFloat = 4

    @State private var image: NSImage?

    var body: some View {
        Group {
            if let image {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Rectangle()
                    .fill(Theme.cardBackground)
                    .overlay {
                        Image(systemName: "music.note")
                            .foregroundColor(Theme.textSecondary)
                    }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .task(id: url) {
            guard let url else { return }
            image = await ImageCache.shared.image(for: url)
        }
    }
}
