import SwiftUI
import WhimsCore

public extension Ramp {
    /// A five-stop watercolor ramp from one picked color: pooled deep, the color, then lighter washes.
    init(_ color: FeelingColor) {
        func mix(_ value: Double, toward target: Double, by amount: Double) -> Double {
            value + (target - value) * amount
        }
        func hex(_ amount: Double, toward target: Double) -> UInt32 {
            let red = UInt32((mix(color.red, toward: target, by: amount) * 255).rounded())
            let green = UInt32((mix(color.green, toward: target, by: amount) * 255).rounded())
            let blue = UInt32((mix(color.blue, toward: target, by: amount) * 255).rounded())
            return red << 16 | green << 8 | blue
        }
        self.init(hex(0.38, toward: 0), hex(0, toward: 1), hex(0.32, toward: 1), hex(0.58, toward: 1), hex(0.86, toward: 1))
    }
}

public extension Color {
    init(_ color: FeelingColor) {
        self.init(red: color.red, green: color.green, blue: color.blue)
    }
}

public extension FeelingColor {
    /// The sRGB components of a SwiftUI color.
    init(_ color: Color) {
        let resolved = color.resolve(in: EnvironmentValues())
        self.init(red: Double(resolved.red), green: Double(resolved.green), blue: Double(resolved.blue))
    }
}

public extension Palette {
    /// A feeling's paint: the custom color when there is one, else its preset's.
    static func paint(for feeling: Feeling) -> Ramp {
        if case let .custom(custom) = feeling, let color = custom.look.paint { return Ramp(color) }
        return ramp(for: feeling.paint)
    }
}

public extension CharacterSpec {
    /// A whim's character wearing a feeling: its face, its paint, and for custom feelings its own line and outline.
    init(kind: Kind, mood: CharacterMood = .done, wearing feeling: Feeling) {
        var body = BodyShape(kind)
        var face = CharacterFace.expression(Expression(feeling.face))
        var line = Palette.ink
        if case let .custom(custom) = feeling {
            let look = custom.look
            if let outline = look.outline { body = BodyShape(outline) }
            switch look.face {
            case let .expression(name):
                if let expression = Expression(rawValue: name) { face = .expression(expression) }
            case let .drawn(strokes):
                face = .drawn(strokes.map { $0.map { CGPoint(x: $0.x, y: $0.y) } })
            case nil:
                break
            }
            if let color = look.line { line = Color(color) }
        }
        self.init(body: body, face: face, mood: mood, paint: Palette.paint(for: feeling), paintAngle: feeling.face.paintAngle, line: line)
    }
}

public extension CharacterView {
    /// The whim's character wearing a feeling, preset or custom.
    init(kind: Kind, mood: Mood = .done, wearing feeling: Feeling, boils: Bool = true, reveal: Bool = false, revealDelay: Double = 0) {
        self.init(
            spec: CharacterSpec(kind: kind, mood: mood.character, wearing: feeling),
            boils: boils,
            reveal: reveal,
            revealDelay: revealDelay
        )
    }
}

/// Where a character's face sits inside a `CharacterView` of a given size, so a drawing pad can map
/// touches straight onto the face. Matches `CharacterRenderer`.
public struct FaceFrame: Sendable {
    /// The face's center, in the view's coordinates.
    public let anchor: CGPoint
    /// The side of the unit square drawn faces are stored in, in points.
    public let span: CGFloat
    /// The face line's width, in points, so the drawing pen matches the character.
    public let penWidth: CGFloat

    public init(body: BodyShape, mood: CharacterMood = .done, in size: CGSize) {
        let side = min(size.width, size.height) * 0.62
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        anchor = Anatomy.faceAnchor(body, center: center, size: side, mood: mood)
        span = side * 0.56
        penWidth = max(1.5, side * 0.042) * 0.86
    }

    /// A touch location as a stored face point.
    public func facePoint(_ location: CGPoint) -> FacePoint {
        FacePoint(x: Double((location.x - anchor.x) / span), y: Double((location.y - anchor.y) / span))
    }
}
