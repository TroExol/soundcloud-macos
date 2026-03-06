import SwiftUI

struct SidebarView: View {
    @Bindable var router: Router

    var body: some View {
        List(selection: Binding(
            get: { router.destination },
            set: { if let val = $0 { router.destination = val } }
        )) {
            Section("Навигация") {
                Label("Главная", systemImage: "house.fill")
                    .tag(NavigationDestination.home)
                Label("Поиск", systemImage: "magnifyingglass")
                    .tag(NavigationDestination.search)
                Label("Библиотека", systemImage: "books.vertical.fill")
                    .tag(NavigationDestination.library)
                Label("Лайки", systemImage: "heart.fill")
                    .tag(NavigationDestination.likes)
            }
        }
        .listStyle(.sidebar)
    }
}
