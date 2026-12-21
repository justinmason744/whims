import SwiftUI

/// The Allo type scale from the round 10 board (`docs/round10/board/src/head.html`).
///
/// Only Regular and Medium. Every style scales with Dynamic Type relative to a system text style,
/// and tracking is tight (about -2%) and scales with the font. Apply with `.whimsType(_:)` so the
/// tracking comes along; `font` alone drops it.
public struct Typography: Hashable, Sendable {
    public let name: String
    public let weight: Allo.Weight
    /// Point size at the default Dynamic Type setting (Large).
    public let size: CGFloat
    /// Letter spacing as a fraction of the size: `-0.02` is -2%.
    public let tracking: CGFloat
    /// The system style this one scales with.
    public let textStyle: Font.TextStyle

    /// The whim itself: the biggest thing on screen, Medium 26.
    public static let whim = Typography("Display/Whim", .medium, 26, -0.02, .title)
    /// Screen titles, Medium 28.
    public static let title1 = Typography("Title/H1", .medium, 28, -0.022, .title)
    /// Section and sheet titles, Medium 22.
    public static let title2 = Typography("Title/H2", .medium, 22, -0.018, .title2)
    /// Rows and buttons, Regular 17.
    public static let bodyLarge = Typography("Body/L", .regular, 17, -0.02, .body)
    /// Supporting text such as a whim's "why", Regular 15.
    public static let bodyMedium = Typography("Body/M", .regular, 15, -0.01, .subheadline)
    /// Small labels, Regular 13.
    public static let caption = Typography("Caption", .regular, 13, -0.005, .footnote)
    /// Tab bar labels, Medium 10.
    public static let tab = Typography("Tab", .medium, 10, 0, .caption2)

    /// Every style, largest first.
    public static let all: [Typography] = [.title1, .whim, .title2, .bodyLarge, .bodyMedium, .caption, .tab]

    /// The Allo font for this style, scaled with Dynamic Type.
    public var font: Font { Allo.font(weight, size: size, relativeTo: textStyle) }

    /// Letter spacing in points for a given (scaled) size.
    public func tracking(atSize scaledSize: CGFloat) -> CGFloat { tracking * scaledSize }

    init(_ name: String, _ weight: Allo.Weight, _ size: CGFloat, _ tracking: CGFloat, _ textStyle: Font.TextStyle) {
        self.name = name
        self.weight = weight
        self.size = size
        self.tracking = tracking
        self.textStyle = textStyle
    }
}

public extension View {
    /// Sets a Whims type style: the Allo font and its tracking, both scaled with Dynamic Type.
    func whimsType(_ style: Typography) -> some View {
        modifier(TypographyModifier(style: style))
    }
}

private struct TypographyModifier: ViewModifier {
    let style: Typography
    @ScaledMetric private var scaledSize: CGFloat

    init(style: Typography) {
        self.style = style
        _scaledSize = ScaledMetric(wrappedValue: style.size, relativeTo: style.textStyle)
    }

    func body(content: Content) -> some View {
        content
            .font(style.font)
            .tracking(style.tracking(atSize: scaledSize))
    }
}
