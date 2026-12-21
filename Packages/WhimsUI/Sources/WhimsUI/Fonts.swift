import CoreText
import Foundation
import SwiftUI

/// Allo, the Whims typeface, bundled in this package under the SIL Open Font License (see `Resources/Fonts/OFL.txt`).
///
/// The fonts are registered for the running process the first time any Allo font is asked for, so the app,
/// SwiftUI previews and tests all get them without an `Info.plist` entry. Calling `register()` early
/// (for example in the app's `init`) is optional.
///
/// Whims uses its own cuts of Allo's variable font: Roundness 25 (Allo's default is 50) and a touch
/// lighter (370 and 460 instead of 400 and 500), so the type reads calm and professional rather than
/// playful. Text and Display optical sizes are both cut; sizes from 24pt use Display.
public enum Allo {
    /// The two weights Whims uses. Headlines stay at Regular or Medium, never heavier.
    public enum Weight: String, CaseIterable, Sendable {
        case regular = "Regular"
        case medium = "Medium"

        /// The PostScript name of the Text cut, as `Font.custom` expects it.
        public var postScriptName: String { "AlloWhimsText-\(rawValue)" }
        /// The PostScript name of the Display cut, for 24pt and up.
        public var displayName: String { "AlloWhimsDisplay-\(rawValue)" }

        public func postScriptName(forSize size: CGFloat) -> String {
            size >= 24 ? displayName : postScriptName
        }
    }

    /// Registers the bundled fonts once. Safe to call any number of times, from any thread.
    @discardableResult
    public static func register() -> Bool { registered }

    /// An Allo font that scales with Dynamic Type relative to `textStyle`.
    public static func font(_ weight: Weight, size: CGFloat, relativeTo textStyle: Font.TextStyle) -> Font {
        register()
        return .custom(weight.postScriptName(forSize: size), size: size, relativeTo: textStyle)
    }

    private static let registered: Bool = Weight.allCases.flatMap { [$0.postScriptName, $0.displayName] }.allSatisfy { name in
        guard let url = Bundle.module.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts") else {
            return false
        }
        var error: Unmanaged<CFError>?
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) { return true }
        // Already registered (by an earlier call or another bundle) counts as success.
        let code = error.map { CFErrorGetCode($0.takeRetainedValue()) }
        return code == CTFontManagerError.alreadyRegistered.rawValue
    }
}
