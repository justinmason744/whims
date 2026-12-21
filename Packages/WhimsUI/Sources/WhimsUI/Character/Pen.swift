import SwiftUI

/// Park–Miller random numbers, so each boil frame redraws the same way every time.
struct InkRandom {
    private var state: Int

    init(seed: Int) {
        state = max(1, abs(seed) % 2_147_483_647)
    }

    /// 0...1
    mutating func next() -> CGFloat {
        state = (state * 16807) % 2_147_483_647
        return CGFloat(state - 1) / 2_147_483_646
    }

    /// -0.5...0.5
    mutating func centered() -> CGFloat {
        next() - 0.5
    }
}

/// How the hand-drawn line behaves.
public struct InkStyle: Hashable, Sendable {
    /// How far each point wanders per redraw, as a share of the line width.
    public var jitter: CGFloat
    /// How much the width swells and thins along the line.
    public var swell: CGFloat

    public init(jitter: CGFloat = 0.3, swell: CGFloat = 0.42) {
        self.jitter = jitter
        self.swell = swell
    }

    public static let standard = InkStyle()
}

/// Draws wobbly, hand-inked marks: varied width, imperfect closure and a faint second pass.
final class Pen {
    let context: GraphicsContext
    var random: InkRandom
    let style: InkStyle
    let color: Color

    init(context: GraphicsContext, seed: Int, style: InkStyle, color: Color) {
        self.context = context
        random = InkRandom(seed: seed)
        self.style = style
        self.color = color
    }

    /// A hand-drawn line through `points`.
    func mark(_ input: [CGPoint], closed: Bool, width: CGFloat, color markColor: Color? = nil) {
        guard input.count > 1 else { return }
        let ink = markColor ?? color
        let jitter = width * style.jitter
        var points = input.map { CGPoint(x: $0.x + random.centered() * jitter, y: $0.y + random.centered() * jitter) }
        if closed { closeImperfectly(&points, width: width) }
        let line = Self.flatten(points)
        let phase = random.next() * 6
        let phase2 = random.next() * 6
        let widths = line.indices.map { index in
            let wave = style.swell * sin(CGFloat(index) * 0.2 + phase) + 0.15 * sin(CGFloat(index) * 0.63 + phase2)
            return max(width * 0.42, width * (0.8 + wave))
        }
        // Round-capped segments, grouped by width so a line is a handful of strokes, not hundreds.
        var byWidth: [Int: Path] = [:]
        for index in 1 ..< line.count {
            let bucket = Int((widths[index] * 4).rounded())
            byWidth[bucket, default: Path()].move(to: line[index - 1])
            byWidth[bucket, default: Path()].addLine(to: line[index])
        }
        for (bucket, path) in byWidth {
            context.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: CGFloat(bucket) / 4, lineCap: .round, lineJoin: .round))
        }
        // A faint second pass, like ink building up where the pen went over the line again.
        var second = Path()
        second.addLines(line.map { CGPoint(x: $0.x + width * 0.16, y: $0.y + width * 0.1) })
        context.stroke(
            second,
            with: .color(ink.opacity(0.26)),
            style: StrokeStyle(lineWidth: width * 0.66, lineCap: .round, lineJoin: .round)
        )
    }

    func line(_ points: [CGPoint], width: CGFloat, color: Color? = nil) {
        mark(points, closed: false, width: width, color: color)
    }

    func curve(_ start: CGPoint, _ control: CGPoint, _ end: CGPoint, width: CGFloat, color: Color? = nil) {
        let points = [
            start,
            CGPoint(x: (start.x + control.x) / 2, y: (start.y + control.y) / 2),
            control,
            CGPoint(x: (control.x + end.x) / 2, y: (control.y + end.y) / 2),
            end
        ]
        mark(points, closed: false, width: width, color: color)
    }

    /// An inked eye or speck.
    func dot(_ center: CGPoint, size: CGFloat, color dotColor: Color? = nil) {
        let x = center.x + random.centered() * size * 0.2
        let y = center.y + random.centered() * size * 0.2
        let radiusX = size * (0.86 + random.next() * 0.18)
        let radiusY = size * (1.04 + random.next() * 0.22)
        let angle = Angle.radians(Double(random.centered() * 0.6))
        let oval = Path(ellipseIn: CGRect(x: -radiusX, y: -radiusY, width: radiusX * 2, height: radiusY * 2))
            .applying(CGAffineTransform(rotationAngle: angle.radians))
            .applying(CGAffineTransform(translationX: x, y: y))
        context.fill(oval, with: .color(dotColor ?? color))
    }

    /// How a character blushes. Each body has its own, so no two read alike.
    enum Blush {
        /// A soft oval wash.
        case wash
        /// Three short pencil hatches.
        case hatch
        /// A few freckle dots.
        case freckles
        /// One slanted dash, drawn with confidence.
        case dash
        /// A wide, low warm glow.
        case glow
    }

    static let blushPink = Color(red: 1, green: 96 / 255, blue: 110 / 255)

    func blush(_ center: CGPoint, size: CGFloat, style: Blush = .wash, lineWidth: CGFloat = 1) {
        let pink = Self.blushPink
        switch style {
        case .wash:
            let oval = Path(ellipseIn: CGRect(x: center.x - size, y: center.y - size * 0.56, width: size * 2, height: size * 1.12))
            context.fill(oval, with: .color(pink.opacity(0.24)))
        case .hatch:
            for index in -1 ... 1 {
                let x = center.x + CGFloat(index) * size * 0.62
                line(
                    [CGPoint(x: x - size * 0.22, y: center.y + size * 0.34), CGPoint(x: x + size * 0.22, y: center.y - size * 0.34)],
                    width: lineWidth * 0.62,
                    color: pink.opacity(0.75)
                )
            }
        case .freckles:
            for (dx, dy) in [(-0.55, -0.1), (0.05, 0.25), (0.55, -0.15)] {
                let point = CGPoint(x: center.x + dx * size, y: center.y + dy * size)
                let radius = size * 0.25
                context.fill(
                    Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)),
                    with: .color(Color(red: 0.9, green: 0.38, blue: 0.34).opacity(0.8))
                )
            }
        case .dash:
            line(
                [CGPoint(x: center.x - size * 0.7, y: center.y + size * 0.2), CGPoint(x: center.x + size * 0.7, y: center.y - size * 0.15)],
                width: lineWidth * 1.4,
                color: pink.opacity(0.55)
            )
        case .glow:
            let oval = Path(ellipseIn: CGRect(x: center.x - size * 1.35, y: center.y - size * 0.4, width: size * 2.7, height: size * 0.8))
            context.fill(oval, with: .color(Color(red: 0.95, green: 0.36, blue: 0.3).opacity(0.34)))
        }
    }

    /// Closed lines either overshoot their start a little or stop just short of it, as a hand does.
    private func closeImperfectly(_ points: inout [CGPoint], width: CGFloat) {
        let first = points[0]
        if random.next() < 0.6 {
            points.append(CGPoint(x: first.x + random.centered() * width * 0.9, y: first.y + random.centered() * width * 0.9))
            let next = points[1]
            points.append(CGPoint(
                x: first.x + (next.x - first.x) * 0.5 + width * 0.55,
                y: first.y + (next.y - first.y) * 0.5 + width * 0.65
            ))
        } else {
            let last = points[points.count - 1]
            points.append(CGPoint(
                x: last.x * 0.6 + first.x * 0.4 + random.centered() * width,
                y: last.y * 0.6 + first.y * 0.4 + random.centered() * width
            ))
        }
    }

    /// Turns control points into a dense polyline along quadratic curves through their midpoints.
    static func flatten(_ points: [CGPoint]) -> [CGPoint] {
        guard points.count > 2 else { return points }
        var out = [points[0]]
        var current = points[0]
        for index in 1 ..< points.count - 1 {
            let control = points[index]
            let end = CGPoint(x: (points[index].x + points[index + 1].x) / 2, y: (points[index].y + points[index + 1].y) / 2)
            for step in 1 ... 6 {
                let u = CGFloat(step) / 6
                let a = (1 - u) * (1 - u), b = 2 * (1 - u) * u, d = u * u
                out.append(CGPoint(x: a * current.x + b * control.x + d * end.x, y: a * current.y + b * control.y + d * end.y))
            }
            current = end
        }
        out.append(points[points.count - 1])
        return out
    }

    /// A smooth closed shape through points (quadratic curves through midpoints).
    static func smooth(_ points: [CGPoint]) -> Path {
        var path = Path()
        let count = points.count
        guard count > 2 else { return path }
        func point(_ index: Int) -> CGPoint { points[(index + count) % count] }
        path.move(to: CGPoint(x: (point(0).x + point(1).x) / 2, y: (point(0).y + point(1).y) / 2))
        for index in 1 ... count {
            let control = point(index), next = point(index + 1)
            path.addQuadCurve(to: CGPoint(x: (control.x + next.x) / 2, y: (control.y + next.y) / 2), control: control)
        }
        path.closeSubpath()
        return path
    }
}
