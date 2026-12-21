#if os(iOS)
import SnapshotTesting
import SwiftUI
import UIKit
import XCTest

/// The phone sizes every component and screen is checked at.
enum SnapshotDevice: String, CaseIterable {
    case se = "SE"
    case iPhone17 = "17"
    case proMax = "17ProMax"

    var size: CGSize {
        switch self {
        case .se: CGSize(width: 375, height: 667)
        case .iPhone17: CGSize(width: 393, height: 852)
        case .proMax: CGSize(width: 440, height: 956)
        }
    }
}

/// Matching tolerances. Text antialiasing differs a little between Macs and simulator runtimes,
/// so a tiny share of pixels may differ and each pixel may drift slightly in color.
enum SnapshotTolerance {
    static let precision: Float = 0.98
    static let perceptualPrecision: Float = 0.98
}

/// Snapshots `view` at 3 phone sizes × light and dark × default and AX3 text: 12 images,
/// named like `tokenSheet.17-dark-AX3.png`. Rendered at 2x to keep references small.
@MainActor
func assertVariants(
    of view: some View,
    record: SnapshotTestingConfiguration.Record? = nil,
    file: StaticString = #filePath,
    testName: String = #function,
    line: UInt = #line
) {
    for device in SnapshotDevice.allCases {
        for style in [UIUserInterfaceStyle.light, .dark] {
            for text in [DynamicTypeSize.large, .accessibility3] {
                let colorScheme: ColorScheme = style == .dark ? .dark : .light
                let traits = UITraitCollection { traits in
                    traits.userInterfaceStyle = style
                    traits.preferredContentSizeCategory = text == .large ? .large : .accessibilityExtraLarge
                    traits.displayScale = 2
                }
                let name = "\(device.rawValue)-\(colorScheme == .dark ? "dark" : "light")-\(text == .large ? "default" : "AX3")"
                let framed = view
                    .environment(\.colorScheme, colorScheme)
                    .environment(\.dynamicTypeSize, text)
                    .frame(width: device.size.width, height: device.size.height)
                    .background(Color(uiColor: .systemBackground))
                withSnapshotTesting(record: record) {
                    assertSnapshot(
                        of: framed,
                        as: .image(
                            precision: SnapshotTolerance.precision,
                            perceptualPrecision: SnapshotTolerance.perceptualPrecision,
                            layout: .fixed(width: device.size.width, height: device.size.height),
                            traits: traits
                        ),
                        named: name,
                        file: file,
                        testName: testName,
                        line: line
                    )
                }
            }
        }
    }
}
#endif
