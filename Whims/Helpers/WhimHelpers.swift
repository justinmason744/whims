import Foundation
import UIKit

func stableRotation(from id: UUID, salt: Int, range: ClosedRange<Double>) -> Double {
    let bytes = withUnsafeBytes(of: id.uuid) { Array($0) }
    let idx = (salt * 5) % bytes.count
    let normalized = Double(bytes[idx]) / 255.0
    return range.lowerBound + normalized * (range.upperBound - range.lowerBound)
}

func loadWhimImage(filename: String) -> UIImage? {
    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent(filename)
    if let data = try? Data(contentsOf: documentsURL),
       let image = UIImage(data: data) {
        return image
    }

    let assetName = (filename as NSString).deletingPathExtension
    if let image = UIImage(named: assetName) {
        return image
    }

    return nil
}
