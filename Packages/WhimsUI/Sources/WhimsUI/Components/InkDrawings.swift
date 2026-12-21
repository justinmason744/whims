import SwiftUI

/// Hand-inked drawings that share the characters' pen: a path that draws itself, sparks and a
/// watercolor pool. All boil gently and hold still with Reduce Motion.
private struct Boiling<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: (Int) -> Content

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0 / 3)) { timeline in
            content(reduceMotion ? 0 : Int(timeline.date.timeIntervalSinceReferenceDate * 3) % 3)
        }
    }
}

/// An ink line through points given as fractions of the view, drawn up to `progress`.
public struct InkPath: View, Animatable {
    let points: [UnitPoint]
    var progress: Double
    let width: CGFloat
    let color: Color

    public nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    public init(_ points: [UnitPoint], progress: Double = 1, width: CGFloat = 4, color: Color = Palette.ink) {
        self.points = points
        self.progress = progress
        self.width = width
        self.color = color
    }

    public var body: some View {
        let progress = progress
        Boiling { boil in
            Canvas { context, size in
                guard progress > 0.02 else { return }
                let absolute = points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
                let pen = Pen(context: context, seed: 77 + boil * 977, style: .standard, color: color)
                pen.line(Self.cut(absolute, at: progress), width: width)
            }
        }
        .accessibilityHidden(true)
    }

    static func cut(_ points: [CGPoint], at progress: Double) -> [CGPoint] {
        guard progress < 1 else { return points }
        let position = Double(points.count - 1) * progress
        let index = Int(position), fraction = CGFloat(position - Double(index))
        var out = Array(points.prefix(index + 1))
        if index < points.count - 1 {
            let a = points[index], b = points[index + 1]
            out.append(CGPoint(x: a.x + (b.x - a.x) * fraction, y: a.y + (b.y - a.y) * fraction))
        }
        return out
    }
}

/// Short ink rays bursting out around a circle, for "they light up".
public struct InkSparks: View, Animatable {
    var grow: Double

    public nonisolated var animatableData: Double {
        get { grow }
        set { grow = newValue }
    }

    public init(grow: Double = 1) {
        self.grow = grow
    }

    public var body: some View {
        let grow = grow
        Boiling { boil in
            Canvas { context, size in
                guard grow > 0 else { return }
                let pen = Pen(context: context, seed: 31 + boil * 977, style: .standard, color: Palette.ink)
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                for index in 0 ..< 9 {
                    let a = CGFloat(index) / 9 * .pi * 2 - 0.3
                    if sin(a) > 0.55 { continue }
                    let inner = size.width * 0.36, outer = inner + size.width * 0.08 * grow
                    pen.line([
                        CGPoint(x: center.x + cos(a) * inner, y: center.y + sin(a) * inner),
                        CGPoint(x: center.x + cos(a) * outer, y: center.y + sin(a) * outer)
                    ], width: 2.6)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// A round puddle of watercolor.
public struct PaintPool: View {
    let ramp: Ramp

    public init(_ ramp: Ramp) {
        self.ramp = ramp
    }

    public var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            var random = InkRandom(seed: Int(size.width) % 7 + 1)
            let shape = (0 ..< 40).map { index -> CGPoint in
                let a = CGFloat(index) / 40 * .pi * 2
                let wobble = 1 + 0.05 * random.centered()
                return CGPoint(x: center.x + cos(a) * size.width * 0.42 * wobble, y: center.y + sin(a) * size.height * 0.4 * wobble)
            }
            Watercolor.paint(context, shape: shape, ramp: ramp, angle: 0.6, seed: Int(size.width) % 9 + 3, scale: 1, alpha: 1)
        }
        .accessibilityHidden(true)
    }
}

/// A wash of watercolor that bleeds past its frame, for backgrounds like the widget's: a few
/// overlapping, off-register blooms of one ramp, darker where they pool.
public struct WatercolorWash: View {
    let ramp: Ramp
    let seed: Int

    public init(_ ramp: Ramp, seed: Int = 3) {
        self.ramp = ramp
        self.seed = seed
    }

    public var body: some View {
        Canvas { context, size in
            var random = InkRandom(seed: seed)
            let blooms: [(CGPoint, CGFloat)] = [
                (CGPoint(x: size.width * 0.78, y: size.height * 0.2), 0.5),
                (CGPoint(x: size.width * 0.16, y: size.height * 0.86), 0.46),
                (CGPoint(x: size.width * 0.55, y: size.height * 0.55), 0.34)
            ]
            for (index, bloom) in blooms.enumerated() {
                let radius = max(size.width, size.height) * bloom.1
                let shape = (0 ..< 44).map { step -> CGPoint in
                    let angle = CGFloat(step) / 44 * .pi * 2
                    let wobble = 1 + 0.07 * random.centered()
                    return CGPoint(
                        x: bloom.0.x + cos(angle) * radius * wobble,
                        y: bloom.0.y + sin(angle) * radius * 0.82 * wobble
                    )
                }
                Watercolor.paint(
                    context, shape: shape, ramp: ramp, angle: 0.5 + CGFloat(index),
                    seed: seed + index * 5, scale: 1, alpha: index == 2 ? 0.45 : 0.7
                )
            }
        }
        .accessibilityHidden(true)
    }
}
