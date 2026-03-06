import Foundation

public final class SoundCloudAPI: @unchecked Sendable {
    public static let baseURL = "https://api-v2.soundcloud.com"

    private let session: URLSession
    private let clientIDProvider: ClientIDProviding
    private let decoder = JSONDecoder.soundcloud

    public var authToken: String?

    public init(session: URLSession = .shared, clientIDProvider: ClientIDProviding) {
        self.session = session
        self.clientIDProvider = clientIDProvider
    }

    public func get<T: Decodable>(_ path: String, query: [String: String] = [:]) async throws -> T {
        let clientID = try await clientIDProvider.getClientID()
        var params = query
        params["client_id"] = clientID
        if let authToken {
            params["oauth_token"] = authToken
        }

        guard var components = URLComponents(string: Self.baseURL + path) else {
            throw APIError.invalidURL
        }
        components.queryItems = params.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await performWithRetry(request: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.httpError(statusCode: 0, data: nil)
        }

        switch httpResponse.statusCode {
        case 200..<300:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.decodingError(error)
            }
        case 401:
            clientIDProvider.invalidate()
            throw APIError.unauthorized
        case 429:
            throw APIError.rateLimited
        default:
            throw APIError.httpError(statusCode: httpResponse.statusCode, data: data)
        }
    }

    public func put(_ path: String, query: [String: String] = [:]) async throws {
        let clientID = try await clientIDProvider.getClientID()
        var params = query
        params["client_id"] = clientID
        if let authToken {
            params["oauth_token"] = authToken
        }

        guard var components = URLComponents(string: Self.baseURL + path) else {
            throw APIError.invalidURL
        }
        components.queryItems = params.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")

        let (_, response) = try await performWithRetry(request: request)
        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            throw APIError.httpError(statusCode: code, data: nil)
        }
    }

    public func delete(_ path: String, query: [String: String] = [:]) async throws {
        let clientID = try await clientIDProvider.getClientID()
        var params = query
        params["client_id"] = clientID
        if let authToken {
            params["oauth_token"] = authToken
        }

        guard var components = URLComponents(string: Self.baseURL + path) else {
            throw APIError.invalidURL
        }
        components.queryItems = params.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")

        let (_, response) = try await performWithRetry(request: request)
        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            throw APIError.httpError(statusCode: code, data: nil)
        }
    }

    public func get<T: Decodable>(from fullURL: String) async throws -> T {
        let clientID = try await clientIDProvider.getClientID()
        guard var components = URLComponents(string: fullURL) else {
            throw APIError.invalidURL
        }
        var queryItems = components.queryItems ?? []
        queryItems.append(URLQueryItem(name: "client_id", value: clientID))
        if let authToken {
            queryItems.append(URLQueryItem(name: "oauth_token", value: authToken))
        }
        components.queryItems = queryItems
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await performWithRetry(request: request)
        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: (response as? HTTPURLResponse)?.statusCode ?? 0, data: nil)
        }
        return try decoder.decode(T.self, from: data)
    }

    public func getStreamURL(from transcodingURL: String) async throws -> URL {
        let clientID = try await clientIDProvider.getClientID()
        guard var components = URLComponents(string: transcodingURL) else {
            throw APIError.invalidURL
        }
        components.queryItems = [URLQueryItem(name: "client_id", value: clientID)]
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")

        let (data, _) = try await session.data(for: request)
        let streamResponse = try decoder.decode(StreamURLResponse.self, from: data)
        guard let streamURL = URL(string: streamResponse.url) else {
            throw APIError.invalidURL
        }
        return streamURL
    }

    private func performWithRetry(request: URLRequest, maxRetries: Int = 3) async throws -> (Data, URLResponse) {
        var lastError: Error?
        for attempt in 0..<maxRetries {
            do {
                return try await session.data(for: request)
            } catch {
                lastError = error
                if attempt < maxRetries - 1 {
                    let delay = UInt64(pow(2.0, Double(attempt))) * 1_000_000_000
                    try await Task.sleep(nanoseconds: delay)
                }
            }
        }
        throw lastError!
    }
}

struct StreamURLResponse: Codable {
    let url: String
}
