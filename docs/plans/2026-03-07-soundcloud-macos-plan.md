# SoundCloud macOS Client — Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Нативный macOS-клиент SoundCloud с полным набором функций: поиск, плеер, лента, лайки, плейлисты, профили, menu bar мини-плеер, media keys.

**Architecture:** Monolith SwiftUI app, разделённый на два SPM-таргета: `SoundCloudCore` (API, Models, Services — тестируемый) и `SoundCloud` (App, Views — executable). Тёмная тема в стиле SoundCloud, @Observable для state management, AVQueuePlayer для аудио.

**Tech Stack:** Swift 5.10, SwiftUI (macOS 14+), AVFoundation, URLSession + async/await, Observation framework, Keychain, NSCache.

---

### Task 1: Project Scaffold

**Files:**
- Create: `Package.swift`
- Create: `Sources/SoundCloudCore/Models/Track.swift` (placeholder)
- Create: `Sources/SoundCloud/App/SoundCloudApp.swift`
- Create: `Sources/SoundCloud/Utilities/Theme.swift`
- Create: `Tests/SoundCloudCoreTests/PlaceholderTests.swift`

**Step 1: Create Package.swift**

```swift
// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "SoundCloud",
    platforms: [.macOS(.v14)],
    targets: [
        .target(
            name: "SoundCloudCore",
            path: "Sources/SoundCloudCore"
        ),
        .executableTarget(
            name: "SoundCloud",
            dependencies: ["SoundCloudCore"],
            path: "Sources/SoundCloud"
        ),
        .testTarget(
            name: "SoundCloudCoreTests",
            dependencies: ["SoundCloudCore"],
            path: "Tests/SoundCloudCoreTests",
            resources: [.copy("Fixtures")]
        )
    ]
)
```

**Step 2: Create directory structure**

```bash
mkdir -p Sources/SoundCloudCore/{Models,API,API/Endpoints,Services}
mkdir -p Sources/SoundCloud/{App,Views/{Sidebar,Home,Search,Player,Library,Profile,MenuBar},Utilities,Utilities/Extensions}
mkdir -p Tests/SoundCloudCoreTests/Fixtures
```

**Step 3: Create minimal app entry point**

`Sources/SoundCloud/App/SoundCloudApp.swift`:
```swift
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
```

**Step 4: Create Theme**

`Sources/SoundCloud/Utilities/Theme.swift`:
```swift
import SwiftUI

enum Theme {
    static let background = Color(hex: 0x111111)
    static let cardBackground = Color(hex: 0x1A1A1A)
    static let accent = Color(hex: 0xFF5500)
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: 0x999999)
    static let cornerRadius: CGFloat = 8
    static let buttonCornerRadius: CGFloat = 4
}

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
```

**Step 5: Create placeholder for SoundCloudCore**

`Sources/SoundCloudCore/Models/Track.swift`:
```swift
import Foundation

public struct Track: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let title: String
}
```

**Step 6: Create placeholder test**

`Tests/SoundCloudCoreTests/PlaceholderTests.swift`:
```swift
import Testing
@testable import SoundCloudCore

@Test func trackDecodable() throws {
    let json = #"{"id": 1, "title": "Test"}"#
    let data = json.data(using: .utf8)!
    let track = try JSONDecoder().decode(Track.self, from: data)
    #expect(track.id == 1)
    #expect(track.title == "Test")
}
```

**Step 7: Build and test**

```bash
swift build
swift test
```
Expected: BUILD SUCCEEDED, tests pass.

**Step 8: Commit**

```bash
git add -A && git commit -m "feat: инициализация проекта — Package.swift, структура, тема, placeholder"
```

---

### Task 2: API Models

**Files:**
- Modify: `Sources/SoundCloudCore/Models/Track.swift`
- Create: `Sources/SoundCloudCore/Models/User.swift`
- Create: `Sources/SoundCloudCore/Models/Playlist.swift`
- Create: `Sources/SoundCloudCore/Models/SearchResult.swift`
- Create: `Sources/SoundCloudCore/Models/Chart.swift`
- Create: `Sources/SoundCloudCore/Models/Transcoding.swift`
- Create: `Sources/SoundCloudCore/Models/PaginatedResponse.swift`
- Create: `Sources/SoundCloudCore/Models/Waveform.swift`
- Create: `Tests/SoundCloudCoreTests/Fixtures/track.json`
- Create: `Tests/SoundCloudCoreTests/Fixtures/user.json`
- Create: `Tests/SoundCloudCoreTests/Fixtures/search_result.json`
- Create: `Tests/SoundCloudCoreTests/ModelsTests.swift`

**Step 1: Write test fixtures (real SoundCloud JSON shapes)**

`Tests/SoundCloudCoreTests/Fixtures/track.json`:
```json
{
  "id": 123456,
  "title": "Test Track",
  "description": "A test track",
  "duration": 210000,
  "full_duration": 210000,
  "permalink_url": "https://soundcloud.com/artist/test-track",
  "artwork_url": "https://i1.sndcdn.com/artworks-000123456-abcdef-large.jpg",
  "waveform_url": "https://wave.sndcdn.com/abcdef.json",
  "playback_count": 1000,
  "likes_count": 50,
  "comment_count": 10,
  "genre": "Electronic",
  "created_at": "2024-01-01T00:00:00Z",
  "user": {
    "id": 789,
    "username": "TestArtist",
    "permalink_url": "https://soundcloud.com/testartist",
    "avatar_url": "https://i1.sndcdn.com/avatars-000789-abcdef-large.jpg",
    "followers_count": 500,
    "track_count": 20
  },
  "media": {
    "transcodings": [
      {
        "url": "https://api-v2.soundcloud.com/media/abc/stream/hls",
        "preset": "mp3_1_0",
        "duration": 210000,
        "format": {
          "protocol": "hls",
          "mime_type": "audio/mpeg"
        }
      },
      {
        "url": "https://api-v2.soundcloud.com/media/abc/stream/progressive",
        "preset": "mp3_1_0",
        "duration": 210000,
        "format": {
          "protocol": "progressive",
          "mime_type": "audio/mpeg"
        }
      }
    ]
  }
}
```

`Tests/SoundCloudCoreTests/Fixtures/user.json`:
```json
{
  "id": 789,
  "username": "TestArtist",
  "full_name": "Test Artist",
  "description": "Electronic music producer",
  "permalink_url": "https://soundcloud.com/testartist",
  "avatar_url": "https://i1.sndcdn.com/avatars-000789-abcdef-large.jpg",
  "followers_count": 500,
  "followings_count": 100,
  "track_count": 20,
  "playlist_count": 5,
  "likes_count": 200
}
```

`Tests/SoundCloudCoreTests/Fixtures/search_result.json`:
```json
{
  "collection": [
    {
      "id": 123456,
      "title": "Test Track",
      "duration": 210000,
      "user": {
        "id": 789,
        "username": "TestArtist"
      },
      "media": { "transcodings": [] }
    }
  ],
  "total_results": 100,
  "next_href": "https://api-v2.soundcloud.com/search?q=test&offset=20"
}
```

**Step 2: Write failing tests**

`Tests/SoundCloudCoreTests/ModelsTests.swift`:
```swift
import Testing
import Foundation
@testable import SoundCloudCore

@Test func decodeTrack() throws {
    let url = Bundle.module.url(forResource: "track", withExtension: "json", subdirectory: "Fixtures")!
    let data = try Data(contentsOf: url)
    let track = try JSONDecoder.soundcloud.decode(Track.self, from: data)
    #expect(track.id == 123456)
    #expect(track.title == "Test Track")
    #expect(track.duration == 210000)
    #expect(track.user.username == "TestArtist")
    #expect(track.transcodings.count == 2)
    #expect(track.transcodings[0].format.protocol == .hls)
    #expect(track.hlsStreamURL != nil)
    #expect(track.progressiveStreamURL != nil)
    #expect(track.artworkURL(size: .large) != nil)
}

@Test func decodeUser() throws {
    let url = Bundle.module.url(forResource: "user", withExtension: "json", subdirectory: "Fixtures")!
    let data = try Data(contentsOf: url)
    let user = try JSONDecoder.soundcloud.decode(User.self, from: data)
    #expect(user.id == 789)
    #expect(user.username == "TestArtist")
    #expect(user.followersCount == 500)
    #expect(user.trackCount == 20)
}

@Test func decodeSearchResult() throws {
    let url = Bundle.module.url(forResource: "search_result", withExtension: "json", subdirectory: "Fixtures")!
    let data = try Data(contentsOf: url)
    let result = try JSONDecoder.soundcloud.decode(PaginatedResponse<Track>.self, from: data)
    #expect(result.collection.count == 1)
    #expect(result.totalResults == 100)
    #expect(result.nextHref != nil)
}
```

**Step 3: Run tests — verify fail**

```bash
swift test
```
Expected: FAIL — models don't exist yet.

**Step 4: Implement all models**

`Sources/SoundCloudCore/Models/Transcoding.swift`:
```swift
import Foundation

public struct Transcoding: Codable, Hashable, Sendable {
    public let url: String
    public let preset: String
    public let duration: Int
    public let format: Format

    public struct Format: Codable, Hashable, Sendable {
        public let `protocol`: StreamProtocol
        public let mimeType: String

        enum CodingKeys: String, CodingKey {
            case `protocol`
            case mimeType = "mime_type"
        }
    }
}

public enum StreamProtocol: String, Codable, Sendable {
    case hls
    case progressive
}

public struct Media: Codable, Hashable, Sendable {
    public let transcodings: [Transcoding]
}
```

`Sources/SoundCloudCore/Models/User.swift`:
```swift
import Foundation

public struct User: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let username: String
    public var fullName: String?
    public var description: String?
    public var permalinkURL: String?
    public var avatarURL: String?
    public var followersCount: Int?
    public var followingsCount: Int?
    public var trackCount: Int?
    public var playlistCount: Int?
    public var likesCount: Int?

    enum CodingKeys: String, CodingKey {
        case id, username, description
        case fullName = "full_name"
        case permalinkURL = "permalink_url"
        case avatarURL = "avatar_url"
        case followersCount = "followers_count"
        case followingsCount = "followings_count"
        case trackCount = "track_count"
        case playlistCount = "playlist_count"
        case likesCount = "likes_count"
    }

    public func avatarURL(size: ImageSize) -> URL? {
        guard let avatarURL else { return nil }
        return URL(string: avatarURL.replacingOccurrences(of: "-large", with: "-\(size.rawValue)"))
    }
}

public enum ImageSize: String, Sendable {
    case small = "small"        // 32x32
    case badge = "badge"        // 47x47
    case large = "large"        // 100x100
    case t300x300 = "t300x300"  // 300x300
    case t500x500 = "t500x500"  // 500x500
    case original = "original"
}
```

Update `Sources/SoundCloudCore/Models/Track.swift`:
```swift
import Foundation

public struct Track: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let title: String
    public var description: String?
    public var duration: Int?
    public var fullDuration: Int?
    public var permalinkURL: String?
    public var artworkUrl: String?
    public var waveformURL: String?
    public var playbackCount: Int?
    public var likesCount: Int?
    public var commentCount: Int?
    public var genre: String?
    public var createdAt: String?
    public var user: User?
    public var media: Media?

    enum CodingKeys: String, CodingKey {
        case id, title, description, duration, genre, user, media
        case fullDuration = "full_duration"
        case permalinkURL = "permalink_url"
        case artworkUrl = "artwork_url"
        case waveformURL = "waveform_url"
        case playbackCount = "playback_count"
        case likesCount = "likes_count"
        case commentCount = "comment_count"
        case createdAt = "created_at"
    }

    public var transcodings: [Transcoding] {
        media?.transcodings ?? []
    }

    public var hlsStreamURL: String? {
        transcodings.first { $0.format.protocol == .hls }?.url
    }

    public var progressiveStreamURL: String? {
        transcodings.first { $0.format.protocol == .progressive }?.url
    }

    public func artworkURL(size: ImageSize) -> URL? {
        guard let artworkUrl else { return nil }
        return URL(string: artworkUrl.replacingOccurrences(of: "-large", with: "-\(size.rawValue)"))
    }

    public var durationFormatted: String {
        guard let duration else { return "0:00" }
        let totalSeconds = duration / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
```

`Sources/SoundCloudCore/Models/Playlist.swift`:
```swift
import Foundation

public struct Playlist: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let title: String
    public var description: String?
    public var duration: Int?
    public var permalinkURL: String?
    public var artworkUrl: String?
    public var trackCount: Int?
    public var likesCount: Int?
    public var user: User?
    public var tracks: [Track]?

    enum CodingKeys: String, CodingKey {
        case id, title, description, duration, user, tracks
        case permalinkURL = "permalink_url"
        case artworkUrl = "artwork_url"
        case trackCount = "track_count"
        case likesCount = "likes_count"
    }
}
```

`Sources/SoundCloudCore/Models/PaginatedResponse.swift`:
```swift
import Foundation

public struct PaginatedResponse<T: Codable & Sendable>: Codable, Sendable {
    public let collection: [T]
    public var totalResults: Int?
    public var nextHref: String?

    enum CodingKeys: String, CodingKey {
        case collection
        case totalResults = "total_results"
        case nextHref = "next_href"
    }
}
```

`Sources/SoundCloudCore/Models/Chart.swift`:
```swift
import Foundation

public struct ChartResponse: Codable, Sendable {
    public let collection: [ChartTrack]
    public var nextHref: String?
    public let genre: String
    public let kind: String

    enum CodingKeys: String, CodingKey {
        case collection, genre, kind
        case nextHref = "next_href"
    }
}

public struct ChartTrack: Codable, Identifiable, Hashable, Sendable {
    public let track: Track
    public var score: Double?

    public var id: Int { track.id }
}
```

`Sources/SoundCloudCore/Models/Waveform.swift`:
```swift
import Foundation

public struct Waveform: Codable, Sendable {
    public let samples: [Float]

    enum CodingKeys: String, CodingKey {
        case samples
    }
}
```

Create JSON decoder extension:

`Sources/SoundCloudCore/API/JSONDecoder+SoundCloud.swift`:
```swift
import Foundation

extension JSONDecoder {
    public static let soundcloud: JSONDecoder = {
        let decoder = JSONDecoder()
        return decoder
    }()
}
```

**Step 5: Run tests — verify pass**

```bash
swift test
```
Expected: ALL PASS.

**Step 6: Commit**

```bash
git add -A && git commit -m "feat: добавить API модели — Track, User, Playlist, Chart, Waveform + тесты"
```

---

### Task 3: HTTP Client + client_id

**Files:**
- Create: `Sources/SoundCloudCore/API/SoundCloudAPI.swift`
- Create: `Sources/SoundCloudCore/API/ClientIDProvider.swift`
- Create: `Sources/SoundCloudCore/API/APIError.swift`
- Create: `Tests/SoundCloudCoreTests/APIClientTests.swift`
- Create: `Tests/SoundCloudCoreTests/Helpers/MockURLProtocol.swift`

**Step 1: Write failing tests**

`Tests/SoundCloudCoreTests/Helpers/MockURLProtocol.swift`:
```swift
import Foundation

final class MockURLProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = Self.requestHandler else {
            client?.urlProtocolDidFinishLoading(self)
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
```

`Tests/SoundCloudCoreTests/APIClientTests.swift`:
```swift
import Testing
import Foundation
@testable import SoundCloudCore

@Test func clientIDExtraction() async throws {
    let html = """
    <html><head></head><body>
    <script crossorigin src="https://a-v2.sndcdn.com/assets/app-123abc.js"></script>
    </body></html>
    """
    let js = """
    ,client_id:"TestClientID12345",
    """

    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [MockURLProtocol.self]
    let session = URLSession(configuration: config)

    var callCount = 0
    MockURLProtocol.requestHandler = { request in
        callCount += 1
        let url = request.url!.absoluteString
        let data: Data
        if url.contains("soundcloud.com") {
            data = html.data(using: .utf8)!
        } else {
            data = js.data(using: .utf8)!
        }
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return (response, data)
    }

    let provider = ClientIDProvider(session: session)
    let clientID = try await provider.fetchClientID()
    #expect(clientID == "TestClientID12345")
}

@Test func apiGetRequest() async throws {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [MockURLProtocol.self]
    let session = URLSession(configuration: config)

    let trackJSON = #"{"id":1,"title":"Hello"}"#
    MockURLProtocol.requestHandler = { request in
        #expect(request.url!.query!.contains("client_id=test123"))
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return (response, trackJSON.data(using: .utf8)!)
    }

    let api = SoundCloudAPI(session: session, clientIDProvider: StaticClientIDProvider(clientID: "test123"))
    let track: Track = try await api.get("/tracks/1")
    #expect(track.id == 1)
    #expect(track.title == "Hello")
}
```

**Step 2: Run test — verify fail**

```bash
swift test
```
Expected: FAIL — SoundCloudAPI, ClientIDProvider don't exist.

**Step 3: Implement**

`Sources/SoundCloudCore/API/APIError.swift`:
```swift
import Foundation

public enum APIError: Error, LocalizedError {
    case invalidURL
    case httpError(statusCode: Int, data: Data?)
    case decodingError(Error)
    case noClientID
    case rateLimited
    case unauthorized

    public var errorDescription: String? {
        switch self {
        case .invalidURL: "Некорректный URL"
        case .httpError(let code, _): "HTTP ошибка: \(code)"
        case .decodingError(let err): "Ошибка декодирования: \(err.localizedDescription)"
        case .noClientID: "Не удалось получить client_id"
        case .rateLimited: "Превышен лимит запросов"
        case .unauthorized: "Требуется авторизация"
        }
    }
}
```

`Sources/SoundCloudCore/API/ClientIDProvider.swift`:
```swift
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
```

`Sources/SoundCloudCore/API/SoundCloudAPI.swift`:
```swift
import Foundation

public final class SoundCloudAPI: Sendable {
    public static let baseURL = "https://api-v2.soundcloud.com"

    private let session: URLSession
    private let clientIDProvider: ClientIDProviding
    private let decoder = JSONDecoder.soundcloud

    public var authToken: String?

    public init(session: URLSession = .shared, clientIDProvider: ClientIDProviding) {
        self.session = session
        self.clientIDProvider = clientIDProvider
    }

    public func get<T: Decodable>(_ path: String, query: [String: String] = []) async throws -> T {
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
```

**Step 4: Run tests — verify pass**

```bash
swift test
```
Expected: ALL PASS.

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: добавить HTTP клиент и провайдер client_id с retry и кешированием"
```

---

### Task 4: API Endpoints

**Files:**
- Create: `Sources/SoundCloudCore/API/Endpoints/SearchEndpoint.swift`
- Create: `Sources/SoundCloudCore/API/Endpoints/TracksEndpoint.swift`
- Create: `Sources/SoundCloudCore/API/Endpoints/UsersEndpoint.swift`
- Create: `Sources/SoundCloudCore/API/Endpoints/ChartsEndpoint.swift`
- Create: `Sources/SoundCloudCore/API/Endpoints/MeEndpoint.swift`
- Create: `Tests/SoundCloudCoreTests/EndpointsTests.swift`

**Step 1: Write failing tests**

`Tests/SoundCloudCoreTests/EndpointsTests.swift`:
```swift
import Testing
import Foundation
@testable import SoundCloudCore

@Test func searchTracks() async throws {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [MockURLProtocol.self]
    let session = URLSession(configuration: config)

    let json = #"{"collection":[{"id":1,"title":"Found"}],"total_results":1}"#
    MockURLProtocol.requestHandler = { request in
        #expect(request.url!.path.contains("/search/tracks"))
        #expect(request.url!.query!.contains("q=test"))
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return (response, json.data(using: .utf8)!)
    }

    let api = SoundCloudAPI(session: session, clientIDProvider: StaticClientIDProvider(clientID: "test"))
    let result = try await api.searchTracks(query: "test")
    #expect(result.collection.count == 1)
    #expect(result.collection[0].title == "Found")
}

@Test func getCharts() async throws {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [MockURLProtocol.self]
    let session = URLSession(configuration: config)

    let json = #"{"collection":[{"track":{"id":1,"title":"Top"}}],"genre":"all-music","kind":"top"}"#
    MockURLProtocol.requestHandler = { request in
        #expect(request.url!.path.contains("/charts"))
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return (response, json.data(using: .utf8)!)
    }

    let api = SoundCloudAPI(session: session, clientIDProvider: StaticClientIDProvider(clientID: "test"))
    let result = try await api.getCharts(kind: .top, genre: .allMusic)
    #expect(result.collection.count == 1)
    #expect(result.collection[0].track.title == "Top")
}
```

**Step 2: Run test — verify fail**

**Step 3: Implement endpoints as extensions on SoundCloudAPI**

`Sources/SoundCloudCore/API/Endpoints/SearchEndpoint.swift`:
```swift
import Foundation

extension SoundCloudAPI {
    public func searchTracks(query: String, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Track> {
        try await get("/search/tracks", query: [
            "q": query, "limit": "\(limit)", "offset": "\(offset)"
        ])
    }

    public func searchUsers(query: String, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<User> {
        try await get("/search/users", query: [
            "q": query, "limit": "\(limit)", "offset": "\(offset)"
        ])
    }

    public func searchPlaylists(query: String, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Playlist> {
        try await get("/search/playlists", query: [
            "q": query, "limit": "\(limit)", "offset": "\(offset)"
        ])
    }

    public func searchAll(query: String, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<SearchItem> {
        try await get("/search", query: [
            "q": query, "limit": "\(limit)", "offset": "\(offset)"
        ])
    }
}
```

`Sources/SoundCloudCore/Models/SearchResult.swift`:
```swift
import Foundation

public enum SearchItem: Codable, Identifiable, Hashable, Sendable {
    case track(Track)
    case user(User)
    case playlist(Playlist)

    public var id: String {
        switch self {
        case .track(let t): "track-\(t.id)"
        case .user(let u): "user-\(u.id)"
        case .playlist(let p): "playlist-\(p.id)"
        }
    }

    private enum CodingKeys: String, CodingKey { case kind }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decodeIfPresent(String.self, forKey: .kind) ?? "track"
        switch kind {
        case "user": self = .user(try User(from: decoder))
        case "playlist": self = .playlist(try Playlist(from: decoder))
        default: self = .track(try Track(from: decoder))
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .track(let t): try t.encode(to: encoder)
        case .user(let u): try u.encode(to: encoder)
        case .playlist(let p): try p.encode(to: encoder)
        }
    }
}
```

`Sources/SoundCloudCore/API/Endpoints/TracksEndpoint.swift`:
```swift
import Foundation

extension SoundCloudAPI {
    public func getTrack(id: Int) async throws -> Track {
        try await get("/tracks/\(id)")
    }

    public func getRelatedTracks(id: Int, limit: Int = 10) async throws -> PaginatedResponse<Track> {
        try await get("/tracks/\(id)/related", query: ["limit": "\(limit)"])
    }
}
```

`Sources/SoundCloudCore/API/Endpoints/UsersEndpoint.swift`:
```swift
import Foundation

extension SoundCloudAPI {
    public func getUser(id: Int) async throws -> User {
        try await get("/users/\(id)")
    }

    public func getUserTracks(id: Int, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Track> {
        try await get("/users/\(id)/tracks", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    public func getUserLikes(id: Int, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Track> {
        try await get("/users/\(id)/likes", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    public func getUserPlaylists(id: Int, limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<Playlist> {
        try await get("/users/\(id)/playlists", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }
}
```

`Sources/SoundCloudCore/API/Endpoints/ChartsEndpoint.swift`:
```swift
import Foundation

public enum ChartKind: String, Sendable {
    case top
    case trending = "new_and_hot"
}

public enum ChartGenre: String, Sendable {
    case allMusic = "soundcloud:genres:all-music"
    case allAudio = "soundcloud:genres:all-audio"
    case electronic = "soundcloud:genres:electronic"
    case hiphop = "soundcloud:genres:hiphoprap"
    case pop = "soundcloud:genres:pop"
    case rock = "soundcloud:genres:rock"
    case ambient = "soundcloud:genres:ambient"
}

extension SoundCloudAPI {
    public func getCharts(kind: ChartKind = .top, genre: ChartGenre = .allMusic, limit: Int = 20) async throws -> ChartResponse {
        try await get("/charts", query: [
            "kind": kind.rawValue,
            "genre": genre.rawValue,
            "limit": "\(limit)"
        ])
    }
}
```

`Sources/SoundCloudCore/API/Endpoints/MeEndpoint.swift`:
```swift
import Foundation

extension SoundCloudAPI {
    public func getMe() async throws -> User {
        try await get("/me")
    }

    public func getMyStream(limit: Int = 20) async throws -> PaginatedResponse<Track> {
        try await get("/stream", query: ["limit": "\(limit)"])
    }

    public func likeTrack(id: Int) async throws {
        let _: EmptyResponse = try await get("/me/likes/\(id)")
    }
}

struct EmptyResponse: Codable {}
```

**Step 4: Run tests — verify pass**

```bash
swift test
```

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: добавить API эндпоинты — Search, Tracks, Users, Charts, Me"
```

---

### Task 5: AudioPlayer Service

**Files:**
- Create: `Sources/SoundCloudCore/Services/AudioPlayer.swift`
- Create: `Tests/SoundCloudCoreTests/AudioPlayerTests.swift`

**Step 1: Write failing tests**

`Tests/SoundCloudCoreTests/AudioPlayerTests.swift`:
```swift
import Testing
import Foundation
@testable import SoundCloudCore

@Test func playerInitialState() {
    let player = AudioPlayerState()
    #expect(player.state == .idle)
    #expect(player.currentTrack == nil)
    #expect(player.queue.isEmpty)
    #expect(player.shuffleEnabled == false)
    #expect(player.repeatMode == .off)
}

@Test func addToQueue() {
    let player = AudioPlayerState()
    let track = Track(id: 1, title: "Test")
    player.addToQueue(track)
    #expect(player.queue.count == 1)
}

@Test func playTrackSetsState() {
    let player = AudioPlayerState()
    let track = Track(id: 1, title: "Test")
    player.play(track: track)
    #expect(player.currentTrack?.id == 1)
    #expect(player.state == .loading)
}

@Test func skipToNext() {
    let player = AudioPlayerState()
    player.play(track: Track(id: 1, title: "A"))
    player.addToQueue(Track(id: 2, title: "B"))
    player.addToQueue(Track(id: 3, title: "C"))
    player.skipToNext()
    #expect(player.currentTrack?.id == 2)
}

@Test func skipToPrevious() {
    let player = AudioPlayerState()
    player.play(track: Track(id: 1, title: "A"))
    player.addToQueue(Track(id: 2, title: "B"))
    player.skipToNext()
    player.skipToPrevious()
    #expect(player.currentTrack?.id == 1)
}

@Test func shuffleQueue() {
    let player = AudioPlayerState()
    for i in 1...20 {
        player.addToQueue(Track(id: i, title: "Track \(i)"))
    }
    player.play(track: player.queue.first!)
    player.shuffleEnabled = true
    player.applyShuffle()
    // После shuffle порядок должен отличаться (с высокой вероятностью для 20 элементов)
    let ids = player.queue.map(\.id)
    let sorted = ids.sorted()
    #expect(ids != sorted)
}

@Test func repeatTrack() {
    let player = AudioPlayerState()
    player.play(track: Track(id: 1, title: "A"))
    player.addToQueue(Track(id: 2, title: "B"))
    player.repeatMode = .track
    player.skipToNext()
    #expect(player.currentTrack?.id == 1) // должен остаться на текущем
}

@Test func repeatQueue() {
    let player = AudioPlayerState()
    player.addToQueue(Track(id: 1, title: "A"))
    player.addToQueue(Track(id: 2, title: "B"))
    player.play(track: player.queue.first!)
    player.repeatMode = .queue
    player.skipToNext() // -> B
    player.skipToNext() // -> A (обратно в начало)
    #expect(player.currentTrack?.id == 1)
}

@Test func playTrackWithQueue() {
    let player = AudioPlayerState()
    let tracks = (1...5).map { Track(id: $0, title: "Track \($0)") }
    player.playTracks(tracks, startingAt: 2)
    #expect(player.currentTrack?.id == 3) // index 2
    #expect(player.queue.count == 5)
}
```

**Step 2: Run test — verify fail**

**Step 3: Implement AudioPlayerState (логика без AVPlayer)**

`Sources/SoundCloudCore/Services/AudioPlayer.swift`:
```swift
import Foundation
import Observation

public enum PlaybackState: Equatable, Sendable {
    case idle
    case loading
    case playing
    case paused
    case error(String)
}

public enum RepeatMode: Sendable {
    case off
    case track
    case queue
}

@Observable
public final class AudioPlayerState {
    public var state: PlaybackState = .idle
    public var currentTrack: Track?
    public var queue: [Track] = []
    public var currentIndex: Int = -1
    public var shuffleEnabled = false
    public var repeatMode: RepeatMode = .off
    public var currentTime: Double = 0
    public var duration: Double = 0
    public var volume: Float = 0.7
    public var history: [Track] = []

    private var originalQueue: [Track] = []

    public init() {}

    public var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }

    public var isPlaying: Bool {
        state == .playing
    }

    public func play(track: Track) {
        if !queue.contains(where: { $0.id == track.id }) {
            queue.insert(track, at: max(0, currentIndex + 1))
        }
        if let idx = queue.firstIndex(where: { $0.id == track.id }) {
            currentIndex = idx
        }
        currentTrack = track
        state = .loading
        currentTime = 0
        if let current = currentTrack {
            history.append(current)
        }
    }

    public func playTracks(_ tracks: [Track], startingAt index: Int = 0) {
        queue = tracks
        originalQueue = tracks
        let safeIndex = min(index, tracks.count - 1)
        currentIndex = safeIndex
        currentTrack = tracks[safeIndex]
        state = .loading
        currentTime = 0
    }

    public func addToQueue(_ track: Track) {
        queue.append(track)
        originalQueue.append(track)
    }

    public func removeFromQueue(at index: Int) {
        guard queue.indices.contains(index) else { return }
        queue.remove(at: index)
        if index < currentIndex {
            currentIndex -= 1
        }
    }

    public func skipToNext() {
        guard !queue.isEmpty else { return }
        if repeatMode == .track {
            currentTime = 0
            state = .loading
            return
        }
        let nextIndex = currentIndex + 1
        if nextIndex < queue.count {
            currentIndex = nextIndex
            currentTrack = queue[nextIndex]
            state = .loading
            currentTime = 0
        } else if repeatMode == .queue {
            currentIndex = 0
            currentTrack = queue[0]
            state = .loading
            currentTime = 0
        }
    }

    public func skipToPrevious() {
        if currentTime > 3 {
            currentTime = 0
            return
        }
        let prevIndex = currentIndex - 1
        if prevIndex >= 0 {
            currentIndex = prevIndex
            currentTrack = queue[prevIndex]
            state = .loading
            currentTime = 0
        }
    }

    public func togglePlayPause() {
        switch state {
        case .playing: state = .paused
        case .paused: state = .playing
        default: break
        }
    }

    public func seek(to time: Double) {
        currentTime = time
    }

    public func seekToFraction(_ fraction: Double) {
        currentTime = fraction * duration
    }

    public func applyShuffle() {
        guard shuffleEnabled, queue.count > 1 else { return }
        let current = currentTrack
        var rest = queue.filter { $0.id != current?.id }
        rest.shuffle()
        if let current {
            queue = [current] + rest
            currentIndex = 0
        } else {
            queue = rest
        }
    }

    public func restoreOrder() {
        let currentID = currentTrack?.id
        queue = originalQueue
        if let currentID, let idx = queue.firstIndex(where: { $0.id == currentID }) {
            currentIndex = idx
        }
    }

    public func clearQueue() {
        queue.removeAll()
        originalQueue.removeAll()
        currentTrack = nil
        currentIndex = -1
        state = .idle
        currentTime = 0
        duration = 0
    }
}
```

**Step 4: Run tests — verify pass**

```bash
swift test
```

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: добавить AudioPlayerState — управление очередью, shuffle, repeat"
```

---

### Task 6: AudioEngine (AVPlayer обёртка)

**Files:**
- Create: `Sources/SoundCloudCore/Services/AudioEngine.swift`

**Step 1: Implement AVPlayer wrapper (не тестируемый unit-тестами, требует аудио)**

`Sources/SoundCloudCore/Services/AudioEngine.swift`:
```swift
import AVFoundation
import Observation

@Observable
public final class AudioEngine {
    private var player = AVPlayer()
    private var timeObserver: Any?
    private let playerState: AudioPlayerState
    private let api: SoundCloudAPI

    public init(playerState: AudioPlayerState, api: SoundCloudAPI) {
        self.playerState = playerState
        self.api = api
        setupTimeObserver()
        setupEndOfTrackObserver()
    }

    deinit {
        if let timeObserver {
            player.removeTimeObserver(timeObserver)
        }
    }

    public func loadAndPlay(track: Track) async {
        playerState.state = .loading
        do {
            let url = try await resolveStreamURL(for: track)
            let item = AVPlayerItem(url: url)
            player.replaceCurrentItem(with: item)
            player.volume = playerState.volume
            player.play()
            playerState.state = .playing
            if let dur = try? await item.asset.load(.duration) {
                playerState.duration = CMTimeGetSeconds(dur)
            }
        } catch {
            playerState.state = .error(error.localizedDescription)
        }
    }

    public func play() {
        player.play()
        playerState.state = .playing
    }

    public func pause() {
        player.pause()
        playerState.state = .paused
    }

    public func togglePlayPause() {
        if playerState.isPlaying {
            pause()
        } else {
            play()
        }
    }

    public func seek(to fraction: Double) {
        let time = CMTime(seconds: fraction * playerState.duration, preferredTimescale: 600)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
        playerState.currentTime = fraction * playerState.duration
    }

    public func setVolume(_ volume: Float) {
        player.volume = volume
        playerState.volume = volume
    }

    private func resolveStreamURL(for track: Track) async throws -> URL {
        if let hlsURL = track.hlsStreamURL {
            return try await api.getStreamURL(from: hlsURL)
        } else if let progressiveURL = track.progressiveStreamURL {
            return try await api.getStreamURL(from: progressiveURL)
        }
        throw APIError.invalidURL
    }

    private func setupTimeObserver() {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            self?.playerState.currentTime = CMTimeGetSeconds(time)
        }
    }

    private func setupEndOfTrackObserver() {
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleTrackEnd()
        }
    }

    private func handleTrackEnd() {
        playerState.skipToNext()
        if let track = playerState.currentTrack {
            Task { await loadAndPlay(track: track) }
        }
    }
}
```

**Step 2: Build**

```bash
swift build
```

**Step 3: Commit**

```bash
git add -A && git commit -m "feat: добавить AudioEngine — AVPlayer обёртка со стримингом и seek"
```

---

### Task 7: ImageCache + Waveform Service

**Files:**
- Create: `Sources/SoundCloudCore/Services/ImageCache.swift`
- Create: `Sources/SoundCloudCore/Services/WaveformService.swift`
- Create: `Tests/SoundCloudCoreTests/WaveformTests.swift`

**Step 1: Write failing test**

`Tests/SoundCloudCoreTests/WaveformTests.swift`:
```swift
import Testing
import Foundation
@testable import SoundCloudCore

@Test func parseWaveform() throws {
    let json = #"{"samples":[0.1,0.5,0.8,0.3,0.6]}"#
    let waveform = try JSONDecoder().decode(Waveform.self, from: json.data(using: .utf8)!)
    #expect(waveform.samples.count == 5)
    #expect(waveform.samples[2] == 0.8)
}
```

**Step 2: Run test — verify pass (Waveform already exists)**

**Step 3: Implement ImageCache**

`Sources/SoundCloudCore/Services/ImageCache.swift`:
```swift
import AppKit
import Foundation

public actor ImageCache {
    public static let shared = ImageCache()

    private let cache = NSCache<NSString, NSImage>()
    private var activeTasks: [String: Task<NSImage?, Error>] = [:]

    private init() {
        cache.countLimit = 200
    }

    public func image(for url: URL) async -> NSImage? {
        let key = url.absoluteString as NSString
        if let cached = cache.object(forKey: key) {
            return cached
        }

        if let existing = activeTasks[url.absoluteString] {
            return try? await existing.value
        }

        let task = Task<NSImage?, Error> {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let image = NSImage(data: data) else { return nil }
            cache.setObject(image, forKey: key)
            return image
        }

        activeTasks[url.absoluteString] = task
        let result = try? await task.value
        activeTasks.removeValue(forKey: url.absoluteString)
        return result
    }
}
```

`Sources/SoundCloudCore/Services/WaveformService.swift`:
```swift
import Foundation

public actor WaveformService {
    public static let shared = WaveformService()
    private var cache: [String: [Float]] = [:]

    private init() {}

    public func getWaveform(url: String) async throws -> [Float] {
        if let cached = cache[url] {
            return cached
        }
        // SoundCloud waveform URL заканчивается на .json
        let jsonURL = url.hasSuffix(".json") ? url : url.replacingOccurrences(of: ".png", with: ".json")
        guard let requestURL = URL(string: jsonURL) else { return [] }

        let (data, _) = try await URLSession.shared.data(from: requestURL)
        let waveform = try JSONDecoder().decode(Waveform.self, from: data)

        let normalized = normalizeWaveform(waveform.samples, targetCount: 200)
        cache[url] = normalized
        return normalized
    }

    private func normalizeWaveform(_ samples: [Float], targetCount: Int) -> [Float] {
        guard !samples.isEmpty else { return [] }
        let maxVal = samples.max() ?? 1
        guard maxVal > 0 else { return Array(repeating: 0, count: targetCount) }

        let step = Double(samples.count) / Double(targetCount)
        return (0..<targetCount).map { i in
            let index = Int(Double(i) * step)
            let safeIndex = min(index, samples.count - 1)
            return samples[safeIndex] / maxVal
        }
    }
}
```

**Step 4: Build and test**

```bash
swift build && swift test
```

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: добавить ImageCache и WaveformService"
```

---

### Task 8: App Shell — Sidebar + Navigation

**Files:**
- Create: `Sources/SoundCloud/App/AppState.swift`
- Create: `Sources/SoundCloud/App/Router.swift`
- Create: `Sources/SoundCloud/Views/Sidebar/SidebarView.swift`
- Create: `Sources/SoundCloud/Views/ContentArea.swift`
- Modify: `Sources/SoundCloud/App/SoundCloudApp.swift`

**Step 1: Implement Router**

`Sources/SoundCloud/App/Router.swift`:
```swift
import SwiftUI
import Observation

enum NavigationDestination: Hashable {
    case home
    case search
    case library
    case likes
    case playlist(id: Int)
    case profile(id: Int)
    case track(id: Int)
}

@Observable
final class Router {
    var destination: NavigationDestination = .home
    var searchQuery: String = ""
}
```

**Step 2: Implement AppState**

`Sources/SoundCloud/App/AppState.swift`:
```swift
import Foundation
import Observation
import SoundCloudCore

@Observable
final class AppState {
    let api: SoundCloudAPI
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine
    let router = Router()

    init() {
        let provider = ClientIDProvider()
        api = SoundCloudAPI(clientIDProvider: provider)
        playerState = AudioPlayerState()
        audioEngine = AudioEngine(playerState: playerState, api: api)
    }
}
```

**Step 3: Implement SidebarView**

`Sources/SoundCloud/Views/Sidebar/SidebarView.swift`:
```swift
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
```

**Step 4: Implement ContentArea**

`Sources/SoundCloud/Views/ContentArea.swift`:
```swift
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
```

**Step 5: Update SoundCloudApp with full shell**

`Sources/SoundCloud/App/SoundCloudApp.swift`:
```swift
import SwiftUI
import SoundCloudCore

@main
struct SoundCloudApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            MainWindow(appState: appState)
        }
        .defaultSize(width: 1100, height: 700)
    }
}

struct MainWindow: View {
    let appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            NavigationSplitView {
                SidebarView(router: appState.router)
                    .frame(minWidth: 180)
            } detail: {
                ContentArea(destination: appState.router.destination, appState: appState)
            }
            .background(Theme.background)

            Divider()

            PlayerBarPlaceholder(playerState: appState.playerState)
        }
        .preferredColorScheme(.dark)
        .background(Theme.background)
    }
}

struct PlayerBarPlaceholder: View {
    let playerState: AudioPlayerState

    var body: some View {
        HStack {
            if let track = playerState.currentTrack {
                Text("\(track.title)")
                    .foregroundColor(Theme.textPrimary)
            } else {
                Text("Ничего не воспроизводится")
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
        }
        .padding()
        .frame(height: 72)
        .background(.ultraThinMaterial)
    }
}
```

**Step 6: Build**

```bash
swift build
```

**Step 7: Commit**

```bash
git add -A && git commit -m "feat: добавить каркас приложения — sidebar, навигация, placeholder player bar"
```

---

### Task 9: Home View — Charts + Trending

**Files:**
- Create: `Sources/SoundCloud/Views/Home/HomeView.swift`
- Create: `Sources/SoundCloud/Views/Home/HomeViewModel.swift`
- Create: `Sources/SoundCloud/Views/Components/TrackRow.swift`
- Create: `Sources/SoundCloud/Views/Components/TrackCard.swift`
- Create: `Sources/SoundCloud/Views/Components/CachedImage.swift`
- Modify: `Sources/SoundCloud/Views/ContentArea.swift`

**Step 1: Create CachedImage component**

`Sources/SoundCloud/Views/Components/CachedImage.swift`:
```swift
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
```

**Step 2: Create TrackRow**

`Sources/SoundCloud/Views/Components/TrackRow.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct TrackRow: View {
    let track: Track
    let onPlay: () -> Void
    var isPlaying = false

    var body: some View {
        HStack(spacing: 12) {
            CachedImage(url: track.artworkURL(size: .large))
                .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(track.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(isPlaying ? Theme.accent : Theme.textPrimary)
                    .lineLimit(1)

                if let user = track.user {
                    Text(user.username)
                        .font(.system(size: 11))
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if let count = track.playbackCount, count > 0 {
                Label("\(formatCount(count))", systemImage: "play.fill")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.textSecondary)
            }

            Text(track.durationFormatted)
                .font(.system(size: 11).monospacedDigit())
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
        .onTapGesture { onPlay() }
        .background(isPlaying ? Theme.accent.opacity(0.1) : .clear)
        .cornerRadius(6)
    }

    private func formatCount(_ n: Int) -> String {
        if n >= 1_000_000 { return String(format: "%.1fM", Double(n) / 1_000_000) }
        if n >= 1_000 { return String(format: "%.1fK", Double(n) / 1_000) }
        return "\(n)"
    }
}
```

**Step 3: Create TrackCard**

`Sources/SoundCloud/Views/Components/TrackCard.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct TrackCard: View {
    let track: Track
    let onPlay: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CachedImage(url: track.artworkURL(size: .t300x300), cornerRadius: Theme.cornerRadius)
                .frame(width: 160, height: 160)

            Text(track.title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.textPrimary)
                .lineLimit(2)

            if let user = track.user {
                Text(user.username)
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
            }
        }
        .frame(width: 160)
        .contentShape(Rectangle())
        .onTapGesture { onPlay() }
    }
}
```

**Step 4: Create HomeViewModel**

`Sources/SoundCloud/Views/Home/HomeViewModel.swift`:
```swift
import Foundation
import Observation
import SoundCloudCore

@Observable
final class HomeViewModel {
    var topTracks: [ChartTrack] = []
    var trendingTracks: [ChartTrack] = []
    var isLoading = false
    var error: String?

    private let api: SoundCloudAPI

    init(api: SoundCloudAPI) {
        self.api = api
    }

    func load() async {
        guard topTracks.isEmpty else { return }
        isLoading = true
        error = nil

        do {
            async let top = api.getCharts(kind: .top, genre: .allMusic, limit: 20)
            async let trending = api.getCharts(kind: .trending, genre: .allMusic, limit: 20)
            let (topResult, trendingResult) = try await (top, trending)
            topTracks = topResult.collection
            trendingTracks = trendingResult.collection
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }
}
```

**Step 5: Create HomeView**

`Sources/SoundCloud/Views/Home/HomeView.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct HomeView: View {
    let appState: AppState
    @State private var viewModel: HomeViewModel

    init(appState: AppState) {
        self.appState = appState
        _viewModel = State(initialValue: HomeViewModel(api: appState.api))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else if let error = viewModel.error {
                    errorView(error)
                } else {
                    trendingSection
                    topChartsSection
                }
            }
            .padding(20)
        }
        .background(Theme.background)
        .task { await viewModel.load() }
    }

    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trending")
                .font(.title2.bold())
                .foregroundColor(Theme.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.trendingTracks) { item in
                        TrackCard(track: item.track) {
                            playTrack(item.track, from: viewModel.trendingTracks.map(\.track))
                        }
                    }
                }
            }
        }
    }

    private var topChartsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Charts")
                .font(.title2.bold())
                .foregroundColor(Theme.textPrimary)

            ForEach(Array(viewModel.topTracks.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 8) {
                    Text("\(index + 1)")
                        .font(.system(size: 14, weight: .bold).monospacedDigit())
                        .foregroundColor(Theme.textSecondary)
                        .frame(width: 24, alignment: .trailing)

                    TrackRow(
                        track: item.track,
                        onPlay: { playTrack(item.track, from: viewModel.topTracks.map(\.track)) },
                        isPlaying: appState.playerState.currentTrack?.id == item.track.id
                    )
                }
            }
        }
    }

    private func playTrack(_ track: Track, from tracks: [Track]) {
        let index = tracks.firstIndex(where: { $0.id == track.id }) ?? 0
        appState.playerState.playTracks(tracks, startingAt: index)
        Task { await appState.audioEngine.loadAndPlay(track: track) }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(Theme.textSecondary)
            Text(message)
                .foregroundColor(Theme.textSecondary)
            Button("Повторить") { Task { await viewModel.load() } }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}
```

**Step 6: Update ContentArea**

Replace placeholder `Text("Главная")` in `ContentArea.swift`:
```swift
case .home:
    HomeView(appState: appState)
```

**Step 7: Build**

```bash
swift build
```

**Step 8: Commit**

```bash
git add -A && git commit -m "feat: добавить Home View с чартами и trending треками"
```

---

### Task 10: Search View

**Files:**
- Create: `Sources/SoundCloud/Views/Search/SearchView.swift`
- Create: `Sources/SoundCloud/Views/Search/SearchViewModel.swift`
- Modify: `Sources/SoundCloud/Views/ContentArea.swift`

**Step 1: Implement SearchViewModel**

`Sources/SoundCloud/Views/Search/SearchViewModel.swift`:
```swift
import Foundation
import Observation
import SoundCloudCore

@Observable
final class SearchViewModel {
    var query: String = ""
    var tracks: [Track] = []
    var users: [User] = []
    var playlists: [Playlist] = []
    var isLoading = false
    var error: String?
    var selectedTab: SearchTab = .tracks

    private let api: SoundCloudAPI
    private var searchTask: Task<Void, Never>?

    init(api: SoundCloudAPI) {
        self.api = api
    }

    func onQueryChanged() {
        searchTask?.cancel()
        guard query.count >= 2 else {
            tracks = []; users = []; playlists = []
            return
        }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 400_000_000) // 400ms debounce
            guard !Task.isCancelled else { return }
            await search()
        }
    }

    private func search() async {
        isLoading = true
        error = nil
        do {
            async let t = api.searchTracks(query: query, limit: 30)
            async let u = api.searchUsers(query: query, limit: 10)
            async let p = api.searchPlaylists(query: query, limit: 10)
            let (tracksResult, usersResult, playlistsResult) = try await (t, u, p)
            guard !Task.isCancelled else { return }
            tracks = tracksResult.collection
            users = usersResult.collection
            playlists = playlistsResult.collection
        } catch {
            if !Task.isCancelled {
                self.error = error.localizedDescription
            }
        }
        isLoading = false
    }
}

enum SearchTab: String, CaseIterable {
    case tracks = "Треки"
    case users = "Исполнители"
    case playlists = "Плейлисты"
}
```

**Step 2: Implement SearchView**

`Sources/SoundCloud/Views/Search/SearchView.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct SearchView: View {
    let appState: AppState
    @State private var viewModel: SearchViewModel

    init(appState: AppState) {
        self.appState = appState
        _viewModel = State(initialValue: SearchViewModel(api: appState.api))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Строка поиска
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Theme.textSecondary)
                TextField("Поиск треков, исполнителей...", text: $viewModel.query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 15))
                    .foregroundColor(Theme.textPrimary)
                    .onChange(of: viewModel.query) { viewModel.onQueryChanged() }

                if !viewModel.query.isEmpty {
                    Button { viewModel.query = ""; viewModel.onQueryChanged() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Theme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)
            .background(Theme.cardBackground)
            .cornerRadius(8)
            .padding(16)

            // Табы
            Picker("", selection: $viewModel.selectedTab) {
                ForEach(SearchTab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)

            // Результаты
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        switch viewModel.selectedTab {
                        case .tracks:
                            ForEach(viewModel.tracks) { track in
                                TrackRow(
                                    track: track,
                                    onPlay: {
                                        let idx = viewModel.tracks.firstIndex(where: { $0.id == track.id }) ?? 0
                                        appState.playerState.playTracks(viewModel.tracks, startingAt: idx)
                                        Task { await appState.audioEngine.loadAndPlay(track: track) }
                                    },
                                    isPlaying: appState.playerState.currentTrack?.id == track.id
                                )
                            }
                        case .users:
                            ForEach(viewModel.users) { user in
                                UserRow(user: user) {
                                    appState.router.destination = .profile(id: user.id)
                                }
                            }
                        case .playlists:
                            ForEach(viewModel.playlists) { playlist in
                                PlaylistRow(playlist: playlist) {
                                    appState.router.destination = .playlist(id: playlist.id)
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .background(Theme.background)
    }
}

struct UserRow: View {
    let user: User
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            CachedImage(url: user.avatarURL(size: .large), cornerRadius: 24)
                .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(user.username)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.textPrimary)
                Text("\(user.followersCount ?? 0) подписчиков")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }
}

struct PlaylistRow: View {
    let playlist: Playlist
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            CachedImage(url: playlist.artworkUrl.flatMap { URL(string: $0) })
                .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(playlist.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.textPrimary)
                Text("\(playlist.trackCount ?? 0) треков")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }
}
```

**Step 3: Update ContentArea**

```swift
case .search:
    SearchView(appState: appState)
```

**Step 4: Build**

```bash
swift build
```

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: добавить Search View с debounce и табами"
```

---

### Task 11: Player Bar + Waveform

**Files:**
- Create: `Sources/SoundCloud/Views/Player/PlayerBar.swift`
- Create: `Sources/SoundCloud/Views/Player/WaveformView.swift`
- Create: `Sources/SoundCloud/Views/Player/QueueView.swift`
- Modify: `Sources/SoundCloud/App/SoundCloudApp.swift` (заменить placeholder)

**Step 1: Implement WaveformView**

`Sources/SoundCloud/Views/Player/WaveformView.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct WaveformView: View {
    let samples: [Float]
    let progress: Double
    let onSeek: (Double) -> Void

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let barWidth: CGFloat = 2
                let gap: CGFloat = 1
                let totalBars = Int(size.width / (barWidth + gap))
                let step = max(1, samples.count / max(totalBars, 1))
                let progressX = size.width * progress

                for i in 0..<totalBars {
                    let sampleIndex = min(i * step, samples.count - 1)
                    let sample = samples.isEmpty ? 0.3 : CGFloat(samples[sampleIndex])
                    let barHeight = max(2, sample * size.height * 0.9)
                    let x = CGFloat(i) * (barWidth + gap)
                    let y = (size.height - barHeight) / 2

                    let rect = CGRect(x: x, y: y, width: barWidth, height: barHeight)
                    let color = x <= progressX ? Theme.accent : Color.gray.opacity(0.4)
                    context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(color))
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let fraction = max(0, min(1, value.location.x / geo.size.width))
                        onSeek(fraction)
                    }
            )
        }
    }
}
```

**Step 2: Implement PlayerBar**

`Sources/SoundCloud/Views/Player/PlayerBar.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct PlayerBar: View {
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine
    @State private var waveformSamples: [Float] = []
    @State private var showQueue = false

    var body: some View {
        VStack(spacing: 0) {
            // Waveform прогресс-бар
            WaveformView(
                samples: waveformSamples,
                progress: playerState.progress,
                onSeek: { fraction in audioEngine.seek(to: fraction) }
            )
            .frame(height: 32)
            .padding(.horizontal, 16)

            HStack(spacing: 16) {
                // Обложка + Info
                trackInfo

                Spacer()

                // Управление
                playbackControls

                Spacer()

                // Время + Доп. кнопки
                rightControls
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .frame(height: 80)
        .background(.ultraThinMaterial)
        .task(id: playerState.currentTrack?.id) {
            await loadWaveform()
        }
        .popover(isPresented: $showQueue) {
            QueueView(playerState: playerState, audioEngine: audioEngine)
                .frame(width: 320, height: 400)
        }
    }

    private var trackInfo: some View {
        HStack(spacing: 10) {
            if let track = playerState.currentTrack {
                CachedImage(url: track.artworkURL(size: .large), cornerRadius: 4)
                    .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(1)
                    if let user = track.user {
                        Text(user.username)
                            .font(.system(size: 11))
                            .foregroundColor(Theme.textSecondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: 200, alignment: .leading)
            }
        }
    }

    private var playbackControls: some View {
        HStack(spacing: 12) {
            Button { toggleShuffle() } label: {
                Image(systemName: "shuffle")
                    .foregroundColor(playerState.shuffleEnabled ? Theme.accent : Theme.textSecondary)
            }
            .buttonStyle(.plain)

            Button { skipPrevious() } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.textPrimary)
            }
            .buttonStyle(.plain)

            Button { togglePlay() } label: {
                Image(systemName: playerState.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(Theme.textPrimary)
            }
            .buttonStyle(.plain)

            Button { skipNext() } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.textPrimary)
            }
            .buttonStyle(.plain)

            Button { cycleRepeat() } label: {
                Image(systemName: playerState.repeatMode == .track ? "repeat.1" : "repeat")
                    .foregroundColor(playerState.repeatMode != .off ? Theme.accent : Theme.textSecondary)
            }
            .buttonStyle(.plain)
        }
    }

    private var rightControls: some View {
        HStack(spacing: 12) {
            Text(formatTime(playerState.currentTime))
                .font(.system(size: 11).monospacedDigit())
                .foregroundColor(Theme.textSecondary)
            Text("/")
                .font(.system(size: 11))
                .foregroundColor(Theme.textSecondary.opacity(0.5))
            Text(formatTime(playerState.duration))
                .font(.system(size: 11).monospacedDigit())
                .foregroundColor(Theme.textSecondary)

            // Громкость
            HStack(spacing: 4) {
                Image(systemName: playerState.volume == 0 ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.textSecondary)
                Slider(value: Binding(
                    get: { Double(playerState.volume) },
                    set: { audioEngine.setVolume(Float($0)) }
                ), in: 0...1)
                .frame(width: 80)
                .tint(Theme.accent)
            }

            Button { showQueue.toggle() } label: {
                Image(systemName: "list.bullet")
                    .foregroundColor(Theme.textSecondary)
            }
            .buttonStyle(.plain)
        }
    }

    private func togglePlay() {
        audioEngine.togglePlayPause()
    }

    private func skipNext() {
        playerState.skipToNext()
        if let track = playerState.currentTrack {
            Task { await audioEngine.loadAndPlay(track: track) }
        }
    }

    private func skipPrevious() {
        playerState.skipToPrevious()
        if let track = playerState.currentTrack {
            Task { await audioEngine.loadAndPlay(track: track) }
        }
    }

    private func toggleShuffle() {
        playerState.shuffleEnabled.toggle()
        if playerState.shuffleEnabled {
            playerState.applyShuffle()
        } else {
            playerState.restoreOrder()
        }
    }

    private func cycleRepeat() {
        switch playerState.repeatMode {
        case .off: playerState.repeatMode = .queue
        case .queue: playerState.repeatMode = .track
        case .track: playerState.repeatMode = .off
        }
    }

    private func loadWaveform() async {
        guard let url = playerState.currentTrack?.waveformURL else {
            waveformSamples = []
            return
        }
        waveformSamples = (try? await WaveformService.shared.getWaveform(url: url)) ?? []
    }

    private func formatTime(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}
```

**Step 3: Implement QueueView**

`Sources/SoundCloud/Views/Player/QueueView.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct QueueView: View {
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Очередь")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
                .padding(12)

            Divider()

            if playerState.queue.isEmpty {
                Text("Очередь пуста")
                    .foregroundColor(Theme.textSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(Array(playerState.queue.enumerated()), id: \.element.id) { index, track in
                            TrackRow(
                                track: track,
                                onPlay: {
                                    playerState.currentIndex = index
                                    playerState.currentTrack = track
                                    Task { await audioEngine.loadAndPlay(track: track) }
                                },
                                isPlaying: playerState.currentTrack?.id == track.id
                            )
                        }
                    }
                    .padding(8)
                }
            }
        }
        .background(Theme.cardBackground)
    }
}
```

**Step 4: Update SoundCloudApp — replace PlayerBarPlaceholder**

In `MainWindow`, replace `PlayerBarPlaceholder(playerState: appState.playerState)` with:
```swift
PlayerBar(playerState: appState.playerState, audioEngine: appState.audioEngine)
```

**Step 5: Build**

```bash
swift build
```

**Step 6: Commit**

```bash
git add -A && git commit -m "feat: добавить Player Bar с waveform визуализацией и очередью"
```

---

### Task 12: Profile View

**Files:**
- Create: `Sources/SoundCloud/Views/Profile/ProfileView.swift`
- Create: `Sources/SoundCloud/Views/Profile/ProfileViewModel.swift`
- Modify: `Sources/SoundCloud/Views/ContentArea.swift`

**Step 1: Implement ProfileViewModel**

`Sources/SoundCloud/Views/Profile/ProfileViewModel.swift`:
```swift
import Foundation
import Observation
import SoundCloudCore

@Observable
final class ProfileViewModel {
    var user: User?
    var tracks: [Track] = []
    var playlists: [Playlist] = []
    var isLoading = false
    var selectedTab: ProfileTab = .tracks

    private let api: SoundCloudAPI
    private let userID: Int

    init(api: SoundCloudAPI, userID: Int) {
        self.api = api
        self.userID = userID
    }

    func load() async {
        isLoading = true
        do {
            async let u = api.getUser(id: userID)
            async let t = api.getUserTracks(id: userID, limit: 30)
            async let p = api.getUserPlaylists(id: userID, limit: 10)
            let (userResult, tracksResult, playlistsResult) = try await (u, t, p)
            user = userResult
            tracks = tracksResult.collection
            playlists = playlistsResult.collection
        } catch {}
        isLoading = false
    }
}

enum ProfileTab: String, CaseIterable {
    case tracks = "Треки"
    case playlists = "Плейлисты"
}
```

**Step 2: Implement ProfileView**

`Sources/SoundCloud/Views/Profile/ProfileView.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct ProfileView: View {
    let appState: AppState
    let userID: Int
    @State private var viewModel: ProfileViewModel

    init(appState: AppState, userID: Int) {
        self.appState = appState
        self.userID = userID
        _viewModel = State(initialValue: ProfileViewModel(api: appState.api, userID: userID))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if viewModel.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 200)
                } else if let user = viewModel.user {
                    profileHeader(user)

                    Picker("", selection: $viewModel.selectedTab) {
                        ForEach(ProfileTab.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(16)

                    switch viewModel.selectedTab {
                    case .tracks:
                        LazyVStack(spacing: 2) {
                            ForEach(viewModel.tracks) { track in
                                TrackRow(
                                    track: track,
                                    onPlay: {
                                        let idx = viewModel.tracks.firstIndex(where: { $0.id == track.id }) ?? 0
                                        appState.playerState.playTracks(viewModel.tracks, startingAt: idx)
                                        Task { await appState.audioEngine.loadAndPlay(track: track) }
                                    },
                                    isPlaying: appState.playerState.currentTrack?.id == track.id
                                )
                            }
                        }
                        .padding(.horizontal, 16)

                    case .playlists:
                        LazyVStack(spacing: 2) {
                            ForEach(viewModel.playlists) { playlist in
                                PlaylistRow(playlist: playlist) {
                                    appState.router.destination = .playlist(id: playlist.id)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
            }
        }
        .background(Theme.background)
        .task { await viewModel.load() }
    }

    private func profileHeader(_ user: User) -> some View {
        VStack(spacing: 12) {
            CachedImage(url: user.avatarURL(size: .t500x500), cornerRadius: 75)
                .frame(width: 150, height: 150)

            Text(user.username)
                .font(.title.bold())
                .foregroundColor(Theme.textPrimary)

            HStack(spacing: 24) {
                stat(value: user.followersCount ?? 0, label: "подписчиков")
                stat(value: user.trackCount ?? 0, label: "треков")
                stat(value: user.playlistCount ?? 0, label: "плейлистов")
            }
        }
        .padding(24)
    }

    private func stat(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Theme.textSecondary)
        }
    }
}
```

**Step 3: Update ContentArea**

```swift
case .profile(let id):
    ProfileView(appState: appState, userID: id)
```

**Step 4: Build and commit**

```bash
swift build
git add -A && git commit -m "feat: добавить Profile View — страница исполнителя"
```

---

### Task 13: Library + Likes Views

**Files:**
- Create: `Sources/SoundCloud/Views/Library/LibraryView.swift`
- Create: `Sources/SoundCloud/Views/Library/LikesView.swift`
- Modify: `Sources/SoundCloud/Views/ContentArea.swift`

**Step 1: Implement LibraryView**

`Sources/SoundCloud/Views/Library/LibraryView.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct LibraryView: View {
    let appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Библиотека")
                .font(.title.bold())
                .foregroundColor(Theme.textPrimary)
                .padding(.horizontal, 20)
                .padding(.top, 20)

            if appState.playerState.history.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.textSecondary)
                    Text("История прослушивания пуста")
                        .foregroundColor(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    Text("Недавно прослушанное")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                        .padding(.horizontal, 20)

                    LazyVStack(spacing: 2) {
                        ForEach(appState.playerState.history.reversed()) { track in
                            TrackRow(
                                track: track,
                                onPlay: {
                                    appState.playerState.play(track: track)
                                    Task { await appState.audioEngine.loadAndPlay(track: track) }
                                },
                                isPlaying: appState.playerState.currentTrack?.id == track.id
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .background(Theme.background)
    }
}
```

**Step 2: Implement LikesView**

`Sources/SoundCloud/Views/Library/LikesView.swift`:
```swift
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
```

**Step 3: Update ContentArea**

```swift
case .library:
    LibraryView(appState: appState)
case .likes:
    LikesView(appState: appState)
```

**Step 4: Build and commit**

```bash
swift build
git add -A && git commit -m "feat: добавить Library и Likes Views"
```

---

### Task 14: Now Playing + Media Keys

**Files:**
- Create: `Sources/SoundCloudCore/Services/NowPlayingService.swift`
- Modify: `Sources/SoundCloudCore/Services/AudioEngine.swift`

**Step 1: Implement NowPlayingService**

`Sources/SoundCloudCore/Services/NowPlayingService.swift`:
```swift
import Foundation
import MediaPlayer

public final class NowPlayingService {
    private let playerState: AudioPlayerState
    private let audioEngine: AudioEngine

    public init(playerState: AudioPlayerState, audioEngine: AudioEngine) {
        self.playerState = playerState
        self.audioEngine = audioEngine
        setupRemoteCommands()
    }

    public func updateNowPlaying() {
        guard let track = playerState.currentTrack else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }

        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyPlaybackDuration: playerState.duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: playerState.currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: playerState.isPlaying ? 1.0 : 0.0
        ]

        if let user = track.user {
            info[MPMediaItemPropertyArtist] = user.username
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info

        // Загрузка обложки
        if let url = track.artworkURL(size: .t500x500) {
            Task {
                guard let image = await ImageCache.shared.image(for: url) else { return }
                let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
                var current = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
                current[MPMediaItemPropertyArtwork] = artwork
                MPNowPlayingInfoCenter.default().nowPlayingInfo = current
            }
        }
    }

    private func setupRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.addTarget { [weak self] _ in
            self?.audioEngine.play()
            return .success
        }

        center.pauseCommand.addTarget { [weak self] _ in
            self?.audioEngine.pause()
            return .success
        }

        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.audioEngine.togglePlayPause()
            return .success
        }

        center.nextTrackCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            self.playerState.skipToNext()
            if let track = self.playerState.currentTrack {
                Task { await self.audioEngine.loadAndPlay(track: track) }
            }
            return .success
        }

        center.previousTrackCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            self.playerState.skipToPrevious()
            if let track = self.playerState.currentTrack {
                Task { await self.audioEngine.loadAndPlay(track: track) }
            }
            return .success
        }

        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self, let posEvent = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            let fraction = posEvent.positionTime / self.playerState.duration
            self.audioEngine.seek(to: fraction)
            return .success
        }
    }
}
```

**Step 2: Wire up in AppState**

Add to `AppState.swift`:
```swift
let nowPlayingService: NowPlayingService

init() {
    let provider = ClientIDProvider()
    api = SoundCloudAPI(clientIDProvider: provider)
    playerState = AudioPlayerState()
    audioEngine = AudioEngine(playerState: playerState, api: api)
    nowPlayingService = NowPlayingService(playerState: playerState, audioEngine: audioEngine)
}
```

**Step 3: Build and commit**

```bash
swift build
git add -A && git commit -m "feat: добавить Now Playing и Media Keys интеграцию"
```

---

### Task 15: Menu Bar Mini-Player

**Files:**
- Create: `Sources/SoundCloud/Views/MenuBar/MenuBarPlayer.swift`
- Modify: `Sources/SoundCloud/App/SoundCloudApp.swift`

**Step 1: Implement MenuBarPlayer**

`Sources/SoundCloud/Views/MenuBar/MenuBarPlayer.swift`:
```swift
import SwiftUI
import SoundCloudCore

struct MenuBarPlayer: View {
    let playerState: AudioPlayerState
    let audioEngine: AudioEngine

    var body: some View {
        VStack(spacing: 12) {
            if let track = playerState.currentTrack {
                HStack(spacing: 10) {
                    CachedImage(url: track.artworkURL(size: .large), cornerRadius: 4)
                        .frame(width: 40, height: 40)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(track.title)
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                        if let user = track.user {
                            Text(user.username)
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                    Spacer()
                }

                // Прогресс
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.3))
                        Capsule()
                            .fill(Theme.accent)
                            .frame(width: geo.size.width * playerState.progress)
                    }
                }
                .frame(height: 3)

                // Кнопки
                HStack(spacing: 20) {
                    Button { skipPrevious() } label: {
                        Image(systemName: "backward.fill")
                    }
                    .buttonStyle(.plain)

                    Button { audioEngine.togglePlayPause() } label: {
                        Image(systemName: playerState.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 18))
                    }
                    .buttonStyle(.plain)

                    Button { skipNext() } label: {
                        Image(systemName: "forward.fill")
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Text("Ничего не воспроизводится")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding(12)
        .frame(width: 250)
    }

    private func skipNext() {
        playerState.skipToNext()
        if let track = playerState.currentTrack {
            Task { await audioEngine.loadAndPlay(track: track) }
        }
    }

    private func skipPrevious() {
        playerState.skipToPrevious()
        if let track = playerState.currentTrack {
            Task { await audioEngine.loadAndPlay(track: track) }
        }
    }
}
```

**Step 2: Add MenuBarExtra to SoundCloudApp**

Update `SoundCloudApp.swift` body:
```swift
var body: some Scene {
    WindowGroup {
        MainWindow(appState: appState)
    }
    .defaultSize(width: 1100, height: 700)

    MenuBarExtra("SoundCloud", systemImage: "music.note") {
        MenuBarPlayer(playerState: appState.playerState, audioEngine: appState.audioEngine)
    }
    .menuBarExtraStyle(.window)
}
```

**Step 3: Build and commit**

```bash
swift build
git add -A && git commit -m "feat: добавить Menu Bar мини-плеер"
```

---

### Task 16: Auth Service

**Files:**
- Create: `Sources/SoundCloudCore/Services/AuthService.swift`
- Create: `Sources/SoundCloudCore/Services/KeychainHelper.swift`
- Create: `Sources/SoundCloud/Views/Auth/LoginView.swift`
- Create: `Tests/SoundCloudCoreTests/KeychainTests.swift`

**Step 1: Implement KeychainHelper**

`Sources/SoundCloudCore/Services/KeychainHelper.swift`:
```swift
import Foundation
import Security

public enum KeychainHelper {
    private static let service = "com.soundcloud.macos"

    public static func save(key: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
        var newQuery = query
        newQuery[kSecValueData as String] = data
        SecItemAdd(newQuery as CFDictionary, nil)
    }

    public static func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    public static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
```

**Step 2: Implement AuthService**

`Sources/SoundCloudCore/Services/AuthService.swift`:
```swift
import Foundation
import Observation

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
```

**Step 3: Implement LoginView (WKWebView-based)**

`Sources/SoundCloud/Views/Auth/LoginView.swift`:
```swift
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
        let url = URL(string: "https://soundcloud.com/connect?client_id=placeholder&redirect_uri=https://soundcloud.com/connect/callback&response_type=token&scope=non-expiring")!
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onToken: onToken)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        let onToken: (String) -> Void

        init(onToken: @escaping (String) -> Void) {
            self.onToken = onToken
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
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
```

**Step 4: Build and commit**

```bash
swift build
git add -A && git commit -m "feat: добавить Auth Service с Keychain и OAuth login"
```

---

### Task 17: Error Handling + Connectivity

**Files:**
- Create: `Sources/SoundCloudCore/Services/NetworkMonitor.swift`
- Create: `Sources/SoundCloud/Views/Components/ToastView.swift`
- Modify: `Sources/SoundCloud/App/SoundCloudApp.swift`

**Step 1: Implement NetworkMonitor**

`Sources/SoundCloudCore/Services/NetworkMonitor.swift`:
```swift
import Foundation
import Network
import Observation

@Observable
public final class NetworkMonitor {
    public var isConnected: Bool = true

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")

    public init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
```

**Step 2: Implement ToastView**

`Sources/SoundCloud/Views/Components/ToastView.swift`:
```swift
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
```

**Step 3: Add NetworkMonitor to AppState and MainWindow**

Add to AppState:
```swift
let networkMonitor = NetworkMonitor()
```

Add to MainWindow body, before NavigationSplitView:
```swift
NetworkBanner(isConnected: appState.networkMonitor.isConnected)
    .animation(.easeInOut, value: appState.networkMonitor.isConnected)
```

**Step 4: Build and commit**

```bash
swift build
git add -A && git commit -m "feat: добавить мониторинг сети и toast-уведомления"
```

---

### Task 18: Final Assembly + Integration Testing

**Step 1: Verify all tests pass**

```bash
swift test
```

**Step 2: Verify build succeeds**

```bash
swift build -c release
```

**Step 3: Wire up NowPlaying updates**

In AudioEngine, after successful `loadAndPlay` and during time updates, call:
```swift
nowPlayingService?.updateNowPlaying()
```

Add `nowPlayingService` property to AudioEngine and set it from AppState after init.

**Step 4: Run the app**

```bash
swift run SoundCloud
```
Verify: окно открывается, тёмная тема, sidebar навигация работает.

**Step 5: Final commit**

```bash
git add -A && git commit -m "feat: финальная сборка — интеграция всех компонентов"
```

---

## Порядок зависимостей

```
Task 1 (scaffold)
  └── Task 2 (models)
       └── Task 3 (HTTP client)
            └── Task 4 (endpoints)
                 ├── Task 5 (AudioPlayerState)
                 │    └── Task 6 (AudioEngine)
                 │         └── Task 11 (Player Bar)
                 │              └── Task 14 (Now Playing)
                 │                   └── Task 15 (Menu Bar)
                 ├── Task 7 (ImageCache + Waveform)
                 └── Task 8 (App Shell)
                      ├── Task 9 (Home View)
                      ├── Task 10 (Search View)
                      ├── Task 12 (Profile View)
                      ├── Task 13 (Library + Likes)
                      └── Task 16 (Auth)
Task 17 (Error Handling) — независимый
Task 18 (Final Assembly) — зависит от всех
```
