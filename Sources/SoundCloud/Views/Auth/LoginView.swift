import SwiftUI
import WebKit
import SoundCloudCore

struct LoginView: View {
    let authService: AuthService
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            HStack {
                Text("Войти в SoundCloud")
                    .font(.headline)
                Spacer()
                Button("Закрыть") { dismiss() }
            }
            .padding()

            LoginWebView(onToken: { token in
                Task {
                    await authService.login(token: token)
                    dismiss()
                }
            })
        }
        .frame(width: 500, height: 600)
    }
}

struct LoginWebView: NSViewRepresentable {
    let onToken: (String) -> Void

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        if let url = URL(string: "https://soundcloud.com/connect?client_id=placeholder&redirect_uri=https://soundcloud.com/connect/callback&response_type=token&scope=non-expiring") {
            webView.load(URLRequest(url: url))
        }
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onToken: onToken)
    }

    @MainActor
    class Coordinator: NSObject, WKNavigationDelegate {
        let onToken: (String) -> Void

        init(onToken: @escaping (String) -> Void) {
            self.onToken = onToken
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void) {
            if let url = navigationAction.request.url,
               let fragment = url.fragment,
               fragment.contains("access_token=") {
                let params = fragment.split(separator: "&").reduce(into: [String: String]()) { dict, pair in
                    let kv = pair.split(separator: "=", maxSplits: 1)
                    if kv.count == 2 { dict[String(kv[0])] = String(kv[1]) }
                }
                if let token = params["access_token"] {
                    onToken(token)
                    decisionHandler(.cancel)
                    return
                }
            }
            decisionHandler(.allow)
        }
    }
}
