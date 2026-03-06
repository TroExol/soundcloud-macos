import SwiftUI
import SoundCloudCore

struct LikesView: View {
    let appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Лайки")
                .font(.title.bold())
                .foregroundColor(Theme.textPrimary)
                .padding(.horizontal, 20)
                .padding(.top, 20)

            Text("Для просмотра лайков необходима авторизация")
                .foregroundColor(Theme.textSecondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.background)
    }
}
