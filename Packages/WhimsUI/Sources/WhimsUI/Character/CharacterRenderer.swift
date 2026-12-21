import SwiftUI

/// Draws one character into a canvas.
///
/// Come to life (`reveal` 0→1): paint blooms 0–0.3, the outline draws itself 0.22–0.55,
/// the face pops in 0.5–0.72, then arms and extras grow out 0.66–1.
enum CharacterRenderer {
    static func draw(
        _ spec: CharacterSpec,
        in context: GraphicsContext,
        center: CGPoint,
        size s: CGFloat,
        time: Double,
        boil: Int,
        reveal: Double,
        style: InkStyle,
        moving: Bool
    ) {
        let clamp = { (value: Double) in min(1, max(0, value)) }
        let easeOut = { (value: Double) in 1 - pow(1 - value, 3) }
        let easeInOut = { (value: Double) in value < 0.5 ? 4 * value * value * value : 1 - pow(-2 * value + 2, 3) / 2 }
        let paintIn = easeOut(clamp(reveal / 0.3))
        let outlineIn = easeInOut(clamp((reveal - 0.22) / 0.33))
        let faceIn = easeInOut(clamp((reveal - 0.5) / 0.22))
        let growIn = CGFloat(easeOut(clamp((reveal - 0.66) / 0.34)))

        let bob = moving ? sin(time * 1.4 + Double(center.x) * 0.01) * Double(s) * 0.008 : 0
        let middle = CGPoint(x: center.x, y: center.y + CGFloat(bob))
        let width = max(1.5, s * 0.042)
        let pen = Pen(context: context, seed: 1234 + boil * 977 + spec.seed, style: style, color: spec.line)
        let outline = Anatomy.points(spec.body, center: middle, size: s)

        if let paint = spec.paint, paintIn > 0 {
            let offset = outline.map { CGPoint(x: $0.x + s * 0.06, y: $0.y + s * 0.065) }
            Watercolor.paint(
                context, shape: splotch(offset, center: middle, seed: spec.body.rawValue.count * 13 + 7),
                ramp: paint, angle: spec.paintAngle, seed: spec.body.rawValue.count,
                scale: 0.55 + 0.45 * CGFloat(paintIn) + 0.06 * sin(CGFloat(paintIn) * .pi), alpha: paintIn
            )
        }
        guard outlineIn > 0 else { return }
        let step = max(1, Int((Double(outline.count) / 16).rounded()))
        let sparse = outline.enumerated().filter { $0.offset % step == 0 }.map(\.element)
        if outlineIn < 1 {
            // Glide, don't step: whole points up to the pen's position, then a point part-way
            // along the next segment, so the line grows smoothly at any frame rate.
            let ring = sparse + [sparse[0]]
            let along = Double(ring.count - 1) * outlineIn
            let whole = Int(along)
            let part = CGFloat(along - Double(whole))
            var drawn = Array(ring.prefix(whole + 1))
            if whole + 1 < ring.count {
                let from = ring[whole], to = ring[whole + 1]
                drawn.append(CGPoint(x: from.x + (to.x - from.x) * part, y: from.y + (to.y - from.y) * part))
            }
            if drawn.count >= 2 { pen.line(drawn, width: width) }
            return
        }
        pen.mark(sparse, closed: true, width: width)
        if spec.body == .gift { extras(spec.body, pen: pen, center: middle, size: s, width: width, grow: growIn) }

        if faceIn > 0 {
            let anchor = Anatomy.faceAnchor(spec.body, center: middle, size: s, mood: spec.mood)
            let pop = CGFloat(0.6 + 0.4 * easeOut(faceIn) + 0.12 * sin(faceIn * .pi))
            var faceContext = context
            faceContext.opacity = min(1, faceIn * 1.6)
            faceContext.translateBy(x: anchor.x, y: anchor.y)
            faceContext.scaleBy(x: pop, y: pop)
            faceContext.translateBy(x: -anchor.x, y: -anchor.y)
            let facePen = Pen(context: faceContext, seed: 4321 + boil * 577 + spec.seed, style: style, color: spec.line)
            let face = FaceDrawer(pen: facePen, anchor: anchor, size: s, width: width * 0.86, color: spec.line)
            switch spec.face {
            case .own: face.drawOwn(spec.body, mood: spec.mood)
            case let .expression(expression): face.draw(expression)
            case let .drawn(strokes): face.drawn(strokes)
            }
        }
        guard growIn > 0 else { return }
        let swing = moving ? sin(time * (spec.body == .star ? 2.6 : 1.6)) * 0.06 : 0
        for (index, arm) in Anatomy.arms(spec.body, mood: spec.mood).enumerated() {
            drawArm(
                pen: pen,
                start: CGPoint(x: middle.x + arm.x * s, y: middle.y + arm.y * s),
                angle: arm.angle + CGFloat(index == 0 ? swing : -swing * 0.5),
                length: arm.length * s * growIn, bend: arm.bend * s * growIn,
                size: s, width: width, grow: growIn
            )
        }
        if spec.body != .gift { extras(spec.body, pen: pen, center: middle, size: s, width: width, grow: growIn) }
    }

    private static func drawArm(
        pen: Pen,
        start: CGPoint,
        angle: CGFloat,
        length: CGFloat,
        bend: CGFloat,
        size s: CGFloat,
        width: CGFloat,
        grow: CGFloat
    ) {
        guard length >= 1 else { return }
        let end = CGPoint(x: start.x + cos(angle) * length, y: start.y + sin(angle) * length)
        let control = CGPoint(
            x: (start.x + end.x) / 2 + cos(angle + .pi / 2) * bend,
            y: (start.y + end.y) / 2 + sin(angle + .pi / 2) * bend
        )
        pen.curve(start, control, end, width: width)
        guard grow >= 0.8 else { return }
        let hand = s * 0.046 * min(1, (grow - 0.8) / 0.2 + 0.3)
        let palm = CGPoint(x: end.x + cos(angle) * hand * 0.75, y: end.y + sin(angle) * hand * 0.75)
        let shape = Path(ellipseIn: CGRect(x: -hand * 1.05, y: -hand * 0.9, width: hand * 2.1, height: hand * 1.8))
            .applying(CGAffineTransform(rotationAngle: angle))
            .applying(CGAffineTransform(translationX: palm.x, y: palm.y))
        pen.context.fill(shape, with: .color(.white))
        let ring = (0 ..< 8).map { index -> CGPoint in
            let a = CGFloat(index) / 8 * .pi * 2
            return CGPoint(x: palm.x + cos(a + angle) * hand * 1.05, y: palm.y + sin(a + angle) * hand * 0.9)
        }
        pen.mark(ring, closed: true, width: width * 0.85)
    }

    private static func extras(_ body: BodyShape, pen: Pen, center: CGPoint, size s: CGFloat, width: CGFloat, grow: CGFloat) {
        let cx = center.x, cy = center.y
        switch body {
        case .sun:
            guard grow >= 0.05 else { return }
            for index in 0 ..< 10 {
                let a = CGFloat(index) / 10 * .pi * 2 + 0.15
                let inner = s * 0.45, outer = s * (0.45 + (0.11 + CGFloat(index % 2) * 0.06) * grow)
                let mid = (inner + outer) / 2
                pen.line([
                    CGPoint(x: cx + cos(a) * inner, y: cy + sin(a) * inner),
                    CGPoint(
                        x: cx + cos(a) * mid + pen.random.centered() * s * 0.02,
                        y: cy + sin(a) * mid + pen.random.centered() * s * 0.02
                    ),
                    CGPoint(x: cx + cos(a) * outer, y: cy + sin(a) * outer)
                ], width: width)
            }
        case .star:
            for sparkle in [(0.5, -0.44, 0.055), (-0.48, 0.4, 0.042)] {
                let x = cx + sparkle.0 * s, y = cy + sparkle.1 * s, z = sparkle.2 * s * grow
                guard z >= 0.5 else { continue }
                pen.line([CGPoint(x: x - z, y: y), CGPoint(x: x + z, y: y)], width: width * 0.8)
                pen.line([CGPoint(x: x, y: y - z), CGPoint(x: x, y: y + z)], width: width * 0.8)
            }
        case .gift:
            pen.line([CGPoint(x: cx - s * 0.35, y: cy - s * 0.13), CGPoint(x: cx + s * 0.35, y: cy - s * 0.12)], width: width * 0.9)
            pen.line([CGPoint(x: cx, y: cy - s * 0.3), CGPoint(x: cx + s * 0.005, y: cy - s * 0.13)], width: width * 0.85)
            for side: CGFloat in [-1, 1] {
                let bowX = cx + side * s * 0.11, bowY = cy - s * 0.4
                pen.mark([
                    CGPoint(x: cx, y: cy - s * 0.31), CGPoint(x: bowX, y: bowY - s * 0.06),
                    CGPoint(x: bowX + side * s * 0.08, y: bowY + s * 0.02), CGPoint(x: cx + side * s * 0.02, y: cy - s * 0.31)
                ], closed: true, width: width * 0.85)
            }
        case .bubble, .heart:
            break
        }
    }

    /// Paint sits slightly off-register from the line, with a looser outline.
    private static func splotch(_ points: [CGPoint], center: CGPoint, seed: Int) -> [CGPoint] {
        var random = InkRandom(seed: seed)
        let phases = (0 ..< 3).map { _ in random.next() * 6 }
        return points.map { point in
            let dx = point.x - center.x, dy = point.y - center.y
            let a = atan2(dy, dx)
            let factor = 1 + 0.06 * sin(a * 2 + phases[0]) + 0.04 * sin(a * 3 + phases[1]) + 0.025 * sin(a * 5 + phases[2])
            return CGPoint(x: center.x + dx * factor, y: center.y + dy * factor)
        }
    }
}
