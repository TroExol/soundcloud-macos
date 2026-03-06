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
