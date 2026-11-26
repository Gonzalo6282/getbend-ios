import ImageIO
import UIKit

/// Images from the server: downloaded once, kept on disk and in memory, and
/// shrunk to the size they're shown at off the main thread.
///
/// 1.0 downloaded every image twice, kept no cache between screens and decoded
/// full-size photos on the main thread while scrolling.
final class ImageLoader {
    static let shared = ImageLoader()

    private let memory = NSCache<NSString, UIImage>()
    private let session: URLSession

    init() {
        memory.totalCostLimit = 80 * 1024 * 1024
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(memoryCapacity: 10 * 1024 * 1024, diskCapacity: 250 * 1024 * 1024,
                                   directory: FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
                                       .appendingPathComponent("Images"))
        config.requestCachePolicy = .returnCacheDataElseLoad
        session = URLSession(configuration: config)
    }

    /// The image at `path`, at most `maxPixels` on its longest side.
    /// Calls back on the main thread; with nil if it can't be loaded.
    func image(at path: String, maxPixels: CGFloat = 1400, completion: @escaping (UIImage?) -> Void) {
        let key = "\(path)#\(Int(maxPixels))" as NSString
        if let cached = memory.object(forKey: key) {
            completion(cached)
            return
        }
        guard let url = URL(string: path) else { completion(nil); return }
        session.dataTask(with: url) { [memory] data, _, _ in
            let image = data.flatMap { Self.downsample($0, maxPixels: maxPixels) }
            if let image {
                memory.setObject(image, forKey: key, cost: Int(image.size.width * image.size.height * image.scale * image.scale * 4))
            }
            DispatchQueue.main.async { completion(image) }
        }.resume()
    }

    /// 1.0's call: shows the placeholder, then the image.
    func obtainImageWithPath(imagePath: String, completionHandler: @escaping (UIImage) -> Void) {
        if let placeholder = UIImage(named: Constants.placeholderImage) { completionHandler(placeholder) }
        image(at: imagePath) { image in if let image { completionHandler(image) } }
    }

    /// Decodes a smaller copy straight away, so nothing is decoded on the main thread later.
    private static func downsample(_ data: Data, maxPixels: CGFloat) -> UIImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else { return nil }
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixels,
        ] as CFDictionary
        guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, options) else { return nil }
        return UIImage(cgImage: cg)
    }
}
