import Testing
import Foundation
@testable import SoundCloudCore

@Test func parseWaveform() throws {
    let json = #"{"samples":[0.1,0.5,0.8,0.3,0.6]}"#
    let waveform = try JSONDecoder().decode(Waveform.self, from: json.data(using: .utf8)!)
    #expect(waveform.samples.count == 5)
    #expect(waveform.samples[2] == 0.8)
}
