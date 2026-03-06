import SwiftUI
import SoundCloudCore

@main
struct SoundCloudApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        Text("SoundCloud")
            .frame(width: 900, height: 600)
    }
}
