import SwiftUI
import WhimsCore

public extension CharacterSpec {
    /// A whim's character, optionally wearing a preset feeling. Same look as `CharacterView(kind:mood:feeling:)`.
    init(kind: Kind, mood: CharacterMood = .done, feeling: FeelingPreset?) {
        self.init(
            body: BodyShape(kind),
            face: feeling.map { .expression(Expression($0)) } ?? .own,
            mood: mood,
            paint: feeling.map { Palette.ramp(for: $0) } ?? Palette.ramp(for: kind),
            paintAngle: feeling.map(\.paintAngle) ?? kind.paintAngle
        )
    }

    /// Only the body's outline and arms, in one color, without the face: for masks, such as light
    /// running along a character's line while its face stays in ink.
    func outlineOnly(_ color: Color = .white) -> CharacterSpec {
        var copy = self
        copy.paint = nil
        copy.face = .drawn([])
        copy.line = color
        return copy
    }
}

/// A hand-inked line drawn with the same pen as the characters, so it matches their outline's
/// width and texture. Points are in the view's own coordinates.
public struct InkStroke: View {
    let points: [CGPoint]
    let width: CGFloat
    let seed: Int
    let color: Color

    public init(_ points: [CGPoint], width: CGFloat, seed: Int = 7, color: Color = Palette.ink) {
        self.points = points
        self.width = width
        self.seed = seed
        self.color = color
    }

    public var body: some View {
        Canvas { context, _ in
            Pen(context: context, seed: seed, style: .standard, color: color)
                .line(points, width: width)
        }
        .accessibilityHidden(true)
    }
}

/// A watercolor block: a bar with gently squared corners and rough, pooled edges.
public struct PaintBlock: View {
    let ramp: Ramp
    let seed: Int

    public init(_ ramp: Ramp, seed: Int = 4) {
        self.ramp = ramp
        self.seed = seed
    }

    public var body: some View {
        Canvas { context, size in
            let inset: CGFloat = 2
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: inset, dy: inset)
            let radius = min(rect.height * 0.32, 12)
            // Walk the rounded rectangle's edge so the watercolor can roughen it.
            var shape: [CGPoint] = []
            let corners: [(CGPoint, CGFloat)] = [
                (CGPoint(x: rect.maxX - radius, y: rect.minY + radius), -.pi / 2),
                (CGPoint(x: rect.maxX - radius, y: rect.maxY - radius), 0),
                (CGPoint(x: rect.minX + radius, y: rect.maxY - radius), .pi / 2),
                (CGPoint(x: rect.minX + radius, y: rect.minY + radius), .pi)
            ]
            for (center, start) in corners {
                for step in 0 ... 6 {
                    let angle = start + CGFloat(step) / 6 * .pi / 2
                    shape.append(CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius))
                }
            }
            // Densify the straight runs so the rough edge reads along the whole bar.
            var dense: [CGPoint] = []
            for index in shape.indices {
                let a = shape[index]
                let b = shape[(index + 1) % shape.count]
                let steps = max(1, Int(hypot(b.x - a.x, b.y - a.y) / 6))
                for step in 0 ..< steps {
                    let t = CGFloat(step) / CGFloat(steps)
                    dense.append(CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t))
                }
            }
            Watercolor.paint(context, shape: dense, ramp: ramp, angle: 0.4, seed: seed, scale: 1, alpha: 1)
        }
        .accessibilityHidden(true)
    }
}
