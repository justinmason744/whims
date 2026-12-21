import SwiftUI
import UIKit
import WhimsCore

/// Saves picked photos on the device and resolves `ImageRef`s to images.
///
/// Refs starting with `file:` are photos saved here; anything else is an asset name in the demo catalog.
/// The live data layer will add remote refs and a cache behind the same `RefImage` view.
struct PhotoStore: Sendable {
    private static let prefix = "file:"

    private var folder: URL {
        let url = URL.documentsDirectory.appending(path: "Photos", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    /// Downsamples to 1600 px on the long side, crops to 1:1, and saves as JPEG.
    func save(_ data: Data) throws -> ImageRef {
        guard let image = UIImage(data: data) else { throw CocoaError(.fileReadCorruptFile) }
        let square = image.squareCropped(maxSide: 1600)
        guard let jpeg = square.jpegData(compressionQuality: 0.85) else { throw CocoaError(.fileWriteUnknown) }
        let name = UUID().uuidString + ".jpg"
        try jpeg.write(to: folder.appending(path: name), options: .atomic)
        return ImageRef(Self.prefix + name)
    }

    func image(for ref: ImageRef) -> Image? {
        if ref.rawValue.hasPrefix(Self.prefix) {
            let name = String(ref.rawValue.dropFirst(Self.prefix.count))
            return UIImage(contentsOfFile: folder.appending(path: name).path()).map(Image.init(uiImage:))
        }
        return Image(ref.rawValue)
    }
}

/// A photo from an `ImageRef`, filling its frame.
struct RefImage: View {
    let ref: ImageRef
    @Environment(\.services) private var services

    var body: some View {
        if let image = services.photos.image(for: ref) {
            Color.clear.overlay(image.resizable().scaledToFill()).clipped()
        } else {
            Color.gray.opacity(0.15)
        }
    }
}

private extension UIImage {
    func squareCropped(maxSide: CGFloat) -> UIImage {
        let side = min(size.width, size.height)
        let target = min(side, maxSide)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: target, height: target), format: format).image { _ in
            let scale = target / side
            let drawSize = CGSize(width: size.width * scale, height: size.height * scale)
            draw(in: CGRect(
                x: (target - drawSize.width) / 2,
                y: (target - drawSize.height) / 2,
                width: drawSize.width,
                height: drawSize.height
            ))
        }
    }
}
