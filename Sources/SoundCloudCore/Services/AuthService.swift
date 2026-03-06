import Foundation
import Observation

@MainActor
@Observable
public final class AuthService {
    public var isLoggedIn: Bool = false
    public var currentUser: User?
    public var accessToken: String?

    private let api: SoundCloudAPI
    private static let tokenKey = "oauth_token"

    public init(api: SoundCloudAPI) {
        self.api = api
        if let token = KeychainHelper.load(key: Self.tokenKey) {
            accessToken = token
            isLoggedIn = true
        }
    }

    public func login(token: String) async {
        accessToken = token
        KeychainHelper.save(key: Self.tokenKey, value: token)
        isLoggedIn = true
        do {
            currentUser = try await api.getMe()
        } catch {}
    }

    public func logout() {
        accessToken = nil
        currentUser = nil
        isLoggedIn = false
        KeychainHelper.delete(key: Self.tokenKey)
    }

    public func loadCurrentUser() async {
        guard isLoggedIn else { return }
        do {
            currentUser = try await api.getMe()
        } catch {
            logout()
        }
    }
}
