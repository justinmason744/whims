import CoreText
import Foundation
import SwiftUI

/// Allo, the Whims typeface, bundled in this package under the SIL Open Font License (see `Resources/Fonts/OFL.txt`).
///
/// The fonts are registered for the running process the first time any Allo font is asked for, so the app,
/// SwiftUI previews and tests all get them without an `Info.plist` entry. Calling `register()` early
/// (for example in the app's `init`) is optional.
public enum Allo {
    /// The two weights Whims uses. Headlines stay at Regular or Medium, never heavier.
    public enum Weight: String, CaseIterable, Sendable {
        case regular = "Allo-Regular"
        case medium = "Allo-Medium"

        /// The PostScript name, as `Font.custom` expects it.
        public var postScriptName: String { rawValue }
    }

    /// Registers the bundled fonts once. Safe to call any number of times, from any thread.
    @discardableResult
    public static func register() -> Bool { registered }

    /// An Allo font that scales with Dynamic Type relative to `textStyle`.
    public static func font(_ weight: Weight, size: CGFloat, relativeTo textStyle: Font.TextStyle) -> Font {
        register()
        return .custom(weight.postScriptName, size: size, relativeTo: textStyle)
    }

    private static let registered: Bool = Weight.allCases.allSatisfy { weight in
        guard let url = Bundle.module.url(forResource: weight.rawValue, withExtension: "otf", subdirectory: "Fonts") else {
            return false
        }
        var error: Unmanaged<CFError>?
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) { return true }
        // Already registered (by an earlier call or another bundle) counts as success.
        let code = error.map { CFErrorGetCode($0.takeRetainedValue()) }
        return code == CTFontManagerError.alreadyRegistered.rawValue
    }
}
