import Foundation

public protocol ClientIDProviding: Sendable {
    func getClientID() async throws -> String
    func invalidate()
}

public final class ClientIDProvider: ClientIDProviding, @unchecked Sendable {
    private let session: URLSession
    private var cachedID: String?
    private var cacheDate: Date?
    private let cacheTTL: TimeInterval = 86400 // 24 часа

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func getClientID() async throws -> String {
        if let cachedID, let cacheDate, Date().timeIntervalSince(cacheDate) < cacheTTL {
            return cachedID
        }
        let id = try await fetchClientID()
        cachedID = id
        cacheDate = Date()
        return id
    }

    public func invalidate() {
        cachedID = nil
        cacheDate = nil
    }

    func fetchClientID() async throws -> String {
        let (htmlData, _) = try await session.data(from: URL(string: "https://soundcloud.com")!)
        let html = String(data: htmlData, encoding: .utf8) ?? ""

        let scriptPattern = #"src="(https://a-v2\.sndcdn\.com/assets/[^"]+\.js)"#
        let scriptRegex = try NSRegularExpression(pattern: scriptPattern)
        let scriptMatches = scriptRegex.matches(in: html, range: NSRange(html.startIndex..., in: html))

        for match in scriptMatches {
            guard let range = Range(match.range(at: 1), in: html) else { continue }
            let scriptURL = String(html[range])

            let (jsData, _) = try await session.data(from: URL(string: scriptURL)!)
            let js = String(data: jsData, encoding: .utf8) ?? ""

            let clientIDPattern = #"client_id:"([a-zA-Z0-9]{32})""#
            let idRegex = try NSRegularExpression(pattern: clientIDPattern)
            if let idMatch = idRegex.firstMatch(in: js, range: NSRange(js.startIndex..., in: js)),
               let idRange = Range(idMatch.range(at: 1), in: js) {
                return String(js[idRange])
            }
        }
        throw APIError.noClientID
    }
}

public final class StaticClientIDProvider: ClientIDProviding {
    private let clientID: String
    public init(clientID: String) { self.clientID = clientID }
    public func getClientID() async throws -> String { clientID }
    public func invalidate() {}
}
