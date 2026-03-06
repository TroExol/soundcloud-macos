import Testing
import Foundation
@testable import SoundCloudCore

// Все тесты, использующие MockURLProtocol, должны быть сериализованы
@Suite(.serialized)
struct APITests {

    @Suite struct ClientIDTests {
        @Test func clientIDExtraction() async throws {
            let html = """
            <html><head></head><body>
            <script crossorigin src="https://a-v2.sndcdn.com/assets/app-123abc.js"></script>
            </body></html>
            """
            let js = """
            ,client_id:"AbCdEfGhIjKlMnOpQrStUvWxYz012345",
            """

            let config = URLSessionConfiguration.ephemeral
            config.protocolClasses = [MockURLProtocol.self]
            let session = URLSession(configuration: config)

            MockURLProtocol.requestHandler = { request in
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
            #expect(clientID == "AbCdEfGhIjKlMnOpQrStUvWxYz012345")
        }
    }

    @Suite struct RequestTests {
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
    }

    @Suite struct EndpointTests {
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
    }
}
