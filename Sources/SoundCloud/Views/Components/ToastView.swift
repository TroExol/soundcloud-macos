import SwiftUI

struct ToastView: View {
    let message: String
    let isError: Bool

    var body: some View {
        Text(message)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isError ? Color.red.opacity(0.9) : Theme.accent.opacity(0.9))
            )
            .shadow(radius: 4)
    }
}

struct NetworkBanner: View {
    let isConnected: Bool

    var body: some View {
        if !isConnected {
            HStack {
                Image(systemName: "wifi.slash")
                Text("Нет подключения к сети")
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(Color.red)
            .transition(.move(edge: .top))
        }
    }
}
