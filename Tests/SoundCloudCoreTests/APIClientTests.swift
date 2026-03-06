import Testing
import Foundation
@testable import SoundCloudCore

@Suite(.serialized)
struct APIClientTests {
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
