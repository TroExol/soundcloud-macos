import SwiftUI

struct ContentArea: View {
    let destination: NavigationDestination
    let appState: AppState

    var body: some View {
        switch destination {
        case .home:
            Text("Главная")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .search:
            Text("Поиск")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .library:
            Text("Библиотека")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .likes:
            Text("Лайки")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .playlist(let id):
            Text("Плейлист \(id)")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .profile(let id):
            Text("Профиль \(id)")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .track(let id):
            Text("Трек \(id)")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
