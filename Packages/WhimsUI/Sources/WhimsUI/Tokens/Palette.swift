import SwiftUI
import WhimsCore

/// Whims colors, from the round 10 board (`docs/round10/board/src/pal.js`).
///
/// Colors are light-mode values for now; dark values arrive with the Figma foundations (WH-010).
public enum Palette {
    /// Body text and lines. `#15161A`.
    public static let ink = Color(hex: 0x15161A)
    /// Secondary text, such as a whim's "why". 64% of `#3C3C43`.
    public static let inkSecondary = Color(hex: 0x3C3C43, opacity: 0.64)
    /// Tertiary text and placeholders. 34% of `#3C3C43`.
    public static let inkTertiary = Color(hex: 0x3C3C43, opacity: 0.34)
    /// Hairlines between rows. 13% of `#3C3C43`.
    public static let separator = Color(hex: 0x3C3C43, opacity: 0.13)

    /// The app ground: a cool grey close to white, drawn as a soft mesh, never flat.
    public static let ground = Ramp(0xE2E5EA, 0xEBEDF1, 0xF3F4F7, 0xF9FAFB, 0xFFFFFF)
    /// The "I did it" pebble's paint while holding.
    public static let hold = Ramp(0x5A78E6, 0x8FA8FF, 0xC3CEFF, 0xE5E9FF, 0xF8F9FF)

    /// Faded paint for "before" states, such as a regular day in onboarding.
    public static let greyPaint = Ramp(0x9AA1AC, 0xB9BEC7, 0xD3D7DE, 0xE6E9EE, 0xF5F6F8)
    /// The line for "before" states.
    public static let greyLine = Color(hex: 0x9CA2AC)

    /// The paint for a kind of whim: its character, its Today tint and its card.
    public static func ramp(for kind: Kind) -> Ramp {
        switch kind {
        case .reachOut: Ramp(0x1F4FE0, 0x4F86FF, 0x9DBBFF, 0xD8E4FF, 0xF6F9FF)
        case .sayIt: Ramp(0xD62E5C, 0xFF5C7A, 0xFF9EA6, 0xFFD3CF, 0xFFF5F2)
        case .stranger: Ramp(0xE2235A, 0xFF5B2E, 0xFF9F1C, 0xFFD45C, 0xFFF6D6)
        case .share: Ramp(0x7A3FD6, 0xA574FF, 0xD2B8FF, 0xEDE3FF, 0xFBF8FF)
        case .wander: Ramp(0xE8590C, 0xFF9433, 0xFFC94D, 0xFFE8A3, 0xFFFBEA)
        }
    }

    /// The paint for a feeling, used only on a note's card.
    public static func ramp(for feeling: FeelingPreset) -> Ramp {
        switch feeling {
        case .brave: Ramp(0x0B7A6B, 0x22B39C, 0x7FDCC9, 0xCFF3EA, 0xF3FCFA)
        case .giddy: Ramp(0xB5179E, 0xE14FC4, 0xF49BE0, 0xFBD5F2, 0xFEF4FC)
        case .lucky: Ramp(0x2B8A3E, 0x51C06A, 0xA3E2A8, 0xDDF5DD, 0xF6FDF5)
        case .proud: Ramp(0xC2255C, 0xF0568C, 0xFF9BBF, 0xFFD6E5, 0xFFF4F8)
        case .awkward: Ramp(0x7048E8, 0x9775FA, 0xC9B6FF, 0xEAE2FF, 0xFAF8FF)
        case .relieved: Ramp(0x1971C2, 0x4DA3F0, 0xA5D2FA, 0xDCEEFE, 0xF5FAFF)
        }
    }

    /// The paint for any feeling, custom ones included (they borrow a preset's paint).
    public static func ramp(for feeling: Feeling) -> Ramp {
        ramp(for: feeling.paint)
    }
}

/// Five stops of one paint, from the deepest pigment to the palest wash.
public struct Ramp: Hashable, Sendable {
    /// The stops as `0xRRGGBB`, deepest first.
    public let hexes: [UInt32]

    public init(_ deep: UInt32, _ strong: UInt32, _ mid: UInt32, _ soft: UInt32, _ wash: UInt32) {
        hexes = [deep, strong, mid, soft, wash]
    }

    /// Pooled pigment at the edge of a wash, and lines on paint.
    public var deep: Color { Color(hex: hexes[0]) }
    /// The paint's main color.
    public var strong: Color { Color(hex: hexes[1]) }
    public var mid: Color { Color(hex: hexes[2]) }
    public var soft: Color { Color(hex: hexes[3]) }
    /// The palest stop, close to paper.
    public var wash: Color { Color(hex: hexes[4]) }
    /// All five stops, deepest first, for gradients.
    public var stops: [Color] { hexes.map { Color(hex: $0) } }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
