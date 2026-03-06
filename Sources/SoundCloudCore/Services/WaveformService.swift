import Foundation

public actor WaveformService {
    public static let shared = WaveformService()
    private var cache: [String: [Float]] = [:]

    private init() {}

    public func getWaveform(url: String) async throws -> [Float] {
        if let cached = cache[url] {
            return cached
        }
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
