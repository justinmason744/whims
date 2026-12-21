import SwiftUI

/// Faces, drawn relative to the face anchor. Each body has its own personality face per mood;
/// expressions replace it on notes and in the feeling picker.
struct FaceDrawer {
    let pen: Pen
    let anchor: CGPoint
    let size: CGFloat
    let width: CGFloat
    let color: Color

    private func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: anchor.x + x * size, y: anchor.y + y * size)
    }

    private func eye(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        pen.dot(point(x, y), size: z * size, color: color)
    }

    private func line(_ points: [(CGFloat, CGFloat)], scale: CGFloat = 1) {
        pen.line(points.map { point($0.0, $0.1) }, width: width * scale, color: color)
    }

    private func curve(_ a: (CGFloat, CGFloat), _ c: (CGFloat, CGFloat), _ b: (CGFloat, CGFloat), scale: CGFloat = 1) {
        pen.curve(point(a.0, a.1), point(c.0, c.1), point(b.0, b.1), width: width * scale, color: color)
    }

    /// A happy closed eye: an arch.
    private func arch(_ x: CGFloat, _ y: CGFloat, _ wide: CGFloat, _ high: CGFloat) {
        curve((x - wide, y), (x, y - high), (x + wide, y))
    }

    /// A relieved closed eye: a cup.
    private func cup(_ x: CGFloat, _ y: CGFloat, _ wide: CGFloat, _ deep: CGFloat) {
        curve((x - wide, y), (x, y + deep), (x + wide, y))
    }

    private func blush(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ style: Pen.Blush = .wash) {
        pen.blush(point(x, y), size: z * size, style: style, lineWidth: width)
    }

    private func mouth(
        _ corners: [(CGFloat, CGFloat)],
        tongue: (CGFloat, CGFloat, CGFloat)? = nil,
        tooth: (CGFloat, CGFloat, CGFloat, CGFloat)? = nil
    ) {
        let outline = corners.map { point($0.0, $0.1) }
        let shape = Pen.smooth(outline)
        var inner = pen.context
        inner.fill(shape, with: .color(color))
        inner.clip(to: shape)
        if let tongue {
            let center = point(tongue.0, tongue.1), radius = tongue.2 * size
            inner.fill(
                Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius * 0.7, width: radius * 2, height: radius * 1.4)),
                with: .color(Color(red: 1, green: 0.48, blue: 0.55))
            )
        }
        if let tooth {
            let origin = point(tooth.0, tooth.1)
            inner.fill(Path(CGRect(x: origin.x, y: origin.y, width: tooth.2 * size, height: tooth.3 * size)), with: .color(.white))
        }
        pen.mark(outline, closed: true, width: width * 0.9, color: color)
    }

    private func drop(_ x: CGFloat, _ y: CGFloat) {
        pen.mark(
            [point(x, y - 0.05), point(x + 0.03, y + 0.01), point(x, y + 0.035), point(x - 0.03, y + 0.01)],
            closed: true,
            width: width * 0.8,
            color: color
        )
    }

    func draw(_ expression: Expression) {
        let gap: CGFloat = 0.1
        switch expression {
        case .nervous:
            eye(-gap, 0, 0.03)
            eye(gap, 0, 0.03)
            line([(-0.07, 0.1), (-0.035, 0.08), (0, 0.1), (0.035, 0.08), (0.07, 0.1)])
            drop(0.2, -0.12)
        case .fine:
            eye(-gap, 0, 0.032)
            eye(gap, 0, 0.032)
            line([(-0.05, 0.1), (0.05, 0.095)])
        case .glad:
            eye(-gap, 0, 0.034)
            eye(gap, 0, 0.034)
            curve((-0.07, 0.08), (0, 0.15), (0.07, 0.08))
            blush(-0.18, 0.07, 0.04)
            blush(0.18, 0.07, 0.04)
        case .proud:
            arch(-gap, 0, 0.045, 0.04)
            arch(gap, 0, 0.045, 0.04)
            mouth([(-0.09, 0.07), (0.09, 0.065), (0.05, 0.16), (-0.04, 0.165)], tongue: (0, 0.14, 0.035))
            blush(-0.2, 0.07, 0.045)
            blush(0.2, 0.07, 0.045)
        case .brave:
            line([(-gap - 0.05, -0.07), (-gap + 0.04, -0.04)])
            line([(gap + 0.05, -0.07), (gap - 0.04, -0.04)])
            eye(-gap, 0, 0.032)
            eye(gap, 0, 0.032)
            curve((-0.08, 0.09), (0, 0.13), (0.08, 0.08))
        case .giddy:
            arch(-gap, 0.01, 0.045, 0.045)
            arch(gap, 0.01, 0.045, 0.045)
            mouth([(-0.08, 0.07), (0.08, 0.07), (0.04, 0.17), (-0.04, 0.17)], tongue: (0, 0.145, 0.035))
            blush(-0.2, 0.07, 0.05)
            blush(0.2, 0.07, 0.05)
        case .lucky:
            eye(-gap, 0, 0.034)
            line([(gap - 0.045, 0.005), (gap + 0.045, -0.005)])
            curve((-0.08, 0.07), (0.01, 0.16), (0.09, 0.06))
            for offset in [(0.0, -1.0), (1.0, 0.0), (0.0, 1.0), (-1.0, 0.0)] {
                eye(0.24 + offset.0 * 0.03, -0.16 + offset.1 * 0.03, 0.024)
            }
        case .awkward:
            eye(-gap, -0.005, 0.028)
            eye(gap + 0.01, 0.01, 0.036)
            line([(-0.08, 0.11), (-0.03, 0.09), (0.02, 0.11), (0.07, 0.09)])
            drop(-0.22, -0.1)
        case .relieved:
            cup(-gap, -0.01, 0.045, 0.03)
            cup(gap, -0.01, 0.045, 0.03)
            curve((-0.06, 0.09), (0, 0.13), (0.06, 0.09))
            line([(0.2, 0.02), (0.27, 0)], scale: 0.7)
            line([(0.21, 0.07), (0.28, 0.07)], scale: 0.7)
        }
    }

    // swiftlint:disable:next cyclomatic_complexity function_body_length
    func drawOwn(_ body: BodyShape, mood: CharacterMood) {
        switch body {
        case .bubble: // eager: mismatched eyes, raised brows, open grin with tongue
            if mood == .done {
                arch(-0.13, 0, 0.05, 0.05)
                arch(0.1, -0.01, 0.042, 0.045)
                mouth([(-0.11, 0.07), (0.1, 0.06), (0.04, 0.21), (-0.05, 0.21)], tongue: (0, 0.18, 0.045))
                blush(-0.25, 0.08, 0.05, .hatch)
                blush(0.22, 0.07, 0.045, .hatch)
            } else {
                let lift: CGFloat = mood == .holding ? 0.015 : 0
                eye(-0.13, -lift, 0.044)
                eye(0.1, -0.02 - lift, 0.031)
                line([(-0.19, -0.1 - lift), (-0.08, -0.125 - lift)], scale: 0.85)
                line([(0.05, -0.115 - lift), (0.15, -0.1 - lift)], scale: 0.85)
                mouth([(-0.09, 0.08), (0.08, 0.07), (0.03, 0.18), (-0.04, 0.18)], tongue: (0, 0.16, 0.035))
            }
        case .heart: // shy: eyes cast down, tiny wobbly mouth, big blush
            switch mood {
            case .done:
                arch(-0.12, 0, 0.045, 0.04)
                arch(0.11, 0, 0.045, 0.04)
                curve((-0.05, 0.09), (0, 0.14), (0.05, 0.09))
            case .holding:
                eye(-0.1, 0.01, 0.028)
                eye(0.12, 0.01, 0.028)
                line([(-0.035, 0.1), (-0.01, 0.087), (0.015, 0.104), (0.04, 0.09)])
            case .waiting:
                eye(-0.13, 0.025, 0.027)
                eye(0.09, 0.03, 0.027)
                line([(-0.2, -0.04), (-0.1, -0.065)], scale: 0.8)
                line([(0.06, -0.06), (0.15, -0.035)], scale: 0.8)
                curve((-0.045, 0.11), (-0.01, 0.13), (0.03, 0.105))
            }
            blush(-0.22, 0.07, 0.06)
            blush(0.21, 0.07, 0.06)
        case .star: // bold: one brow up, a wink, a lopsided grin with one tooth
            line([(-0.17, -0.13), (-0.06, -0.18)])
            switch mood {
            case .done:
                arch(-0.11, -0.05, 0.045, 0.04)
                arch(0.1, -0.05, 0.045, 0.04)
                mouth(
                    [(-0.15, 0.04), (0.15, 0.01), (0.06, 0.19), (-0.06, 0.19)],
                    tongue: (0.01, 0.16, 0.045),
                    tooth: (-0.05, 0.035, 0.05, 0.045)
                )
                blush(0.22, 0.04, 0.05, .dash)
            case .holding:
                eye(-0.11, -0.05, 0.038)
                eye(0.1, -0.05, 0.038)
                pen.mark([point(0, 0.07), point(0.035, 0.1), point(0, 0.135), point(-0.035, 0.1)], closed: true, width: width, color: color)
            case .waiting:
                eye(-0.11, -0.05, 0.036)
                arch(0.1, -0.05, 0.045, 0.035)
                mouth([(-0.14, 0.05), (0.13, 0.02), (0.04, 0.15), (-0.05, 0.16)], tooth: (-0.05, 0.04, 0.045, 0.04))
            }
        case .gift: // generous: wide-set little eyes, brows up in anticipation, a cat smile
            switch mood {
            case .done:
                arch(-0.11, 0, 0.045, 0.04)
                arch(0.11, 0, 0.045, 0.04)
                mouth([(-0.06, 0.07), (0.06, 0.07), (0.03, 0.14), (-0.03, 0.14)], tongue: (0, 0.125, 0.03))
            case .holding:
                eye(-0.12, -0.005, 0.034)
                eye(0.12, -0.005, 0.034)
                line([(-0.17, -0.1), (-0.08, -0.115)], scale: 0.8)
                line([(0.08, -0.115), (0.17, -0.1)], scale: 0.8)
                let ring = (0 ..< 10).map { index -> CGPoint in
                    let a = CGFloat(index) / 10 * .pi * 2
                    return point(cos(a) * 0.028, 0.1 + sin(a) * 0.034)
                }
                pen.mark(ring, closed: true, width: width, color: color)
            case .waiting:
                eye(-0.12, 0, 0.03)
                eye(0.12, 0, 0.03)
                line([(-0.17, -0.085), (-0.085, -0.1)], scale: 0.8)
                line([(0.085, -0.1), (0.17, -0.085)], scale: 0.8)
                // A little "w": two soft cups side by side.
                curve((-0.07, 0.08), (-0.035, 0.125), (0, 0.085))
                curve((0, 0.085), (0.035, 0.125), (0.07, 0.08))
            }
            blush(-0.21, 0.07, 0.045, .freckles)
            blush(0.21, 0.07, 0.045, .freckles)
        case .sun: // curious: looking off to the side, one brow up, whistling
            if mood == .done {
                arch(-0.1, 0, 0.042, 0.04)
                arch(0.1, 0, 0.042, 0.04)
                curve((-0.08, 0.09), (0, 0.16), (0.08, 0.09))
            } else {
                let look: CGFloat = mood == .waiting ? 0.03 : 0
                eye(-0.09 + look, -0.01, 0.032)
                eye(0.1 + look, -0.02, 0.032)
                curve((0.05, -0.1), (0.1, -0.135), (0.15, -0.11), scale: 0.85)
                let radius: CGFloat = mood == .holding ? 0.036 : 0.026
                let ring = (0 ..< 10).map { index -> CGPoint in
                    let a = CGFloat(index) / 10 * .pi * 2
                    return point(0.03 + look * 0.6 + cos(a) * radius, 0.11 + sin(a) * radius * 1.25)
                }
                pen.mark(ring, closed: true, width: width, color: color)
            }
            blush(-0.21, 0.065, 0.06, .glow)
            blush(0.21, 0.065, 0.06, .glow)
        }
    }

    /// A face someone drew: strokes in a unit square centered on the anchor.
    func drawn(_ strokes: [[CGPoint]]) {
        let span = size * 0.56
        for stroke in strokes where stroke.count > 1 {
            pen.line(stroke.map { CGPoint(x: anchor.x + $0.x * span, y: anchor.y + $0.y * span) }, width: width, color: color)
        }
    }
}
