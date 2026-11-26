import CryptoKit
import Foundation

/// Workout videos from the server, saved after the first download so the next
/// time they start instantly (and work offline). Downloads only on Wi-Fi;
/// keeps the 6 most recent videos; iOS can clear them when space is low.
final class VideoCache: NSObject {
    static let shared = VideoCache()

    private let folder: URL
    private let queue = DispatchQueue(label: "VideoCache")
    private var downloading: Set<URL> = []
    private let session: URLSession
    private let keep = 6

    override init() {
        folder = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("Videos")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let config = URLSessionConfiguration.default
        config.allowsExpensiveNetworkAccess = false   // not on mobile data
        config.allowsConstrainedNetworkAccess = false // not in Low Data Mode
        session = URLSession(configuration: config)
    }

    private func file(for remote: URL) -> URL {
        let hash = SHA256.hash(data: Data(remote.absoluteString.utf8)).map { String(format: "%02x", $0) }.joined()
        return folder.appendingPathComponent(hash).appendingPathExtension(remote.pathExtension.isEmpty ? "mp4" : remote.pathExtension)
    }

    /// The saved copy, if there is one.
    func localFile(for remote: URL) -> URL? {
        let local = file(for: remote)
        guard FileManager.default.fileExists(atPath: local.path) else { return nil }
        // Marks it as recently used, so it isn't the next one removed.
        try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: local.path)
        return local
    }

    /// Starts saving the video in the background (no-op if saved or already downloading).
    func prefetch(_ remote: URL) {
        guard remote.scheme?.hasPrefix("http") == true else { return }
        queue.async { [self] in
            let target = file(for: remote)
            guard !FileManager.default.fileExists(atPath: target.path), !downloading.contains(remote) else { return }
            downloading.insert(remote)
            session.downloadTask(with: remote) { [self] location, response, _ in
                defer { queue.async { self.downloading.remove(remote) } }
                guard let location, (response as? HTTPURLResponse)?.statusCode == 200 else { return }
                try? FileManager.default.removeItem(at: target)
                try? FileManager.default.moveItem(at: location, to: target)
                queue.async { self.trim() }
            }.resume()
        }
    }

    private func trim() {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
        let sorted = files.sorted {
            let a = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            let b = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            return a > b
        }
        sorted.dropFirst(keep).forEach { try? fm.removeItem(at: $0) }
    }
}
