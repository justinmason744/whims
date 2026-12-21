import SwiftUI
import WhimsCore

/// The outline a character is drawn from. Add a case and a `points` branch to add a new body.
public enum BodyShape: String, CaseIterable, Hashable, Sendable {
    case bubble, heart, star, gift, sun

    public init(_ kind: Kind) {
        switch kind {
        case .reachOut: self = .bubble
        case .sayIt: self = .heart
        case .stranger: self = .star
        case .share: self = .gift
        case .wander: self = .sun
        }
    }
}

/// A face that replaces the body's own: one per feeling, plus a few extra for custom feelings.
public enum Expression: String, CaseIterable, Hashable, Sendable {
    case brave, giddy, lucky, proud, awkward, relieved, glad, fine, nervous

    public init(_ feeling: FeelingPreset) {
        switch feeling {
        case .brave: self = .brave
        case .giddy: self = .giddy
        case .lucky: self = .lucky
        case .proud: self = .proud
        case .awkward: self = .awkward
        case .relieved: self = .relieved
        }
    }
}

public enum CharacterFace: Hashable, Sendable {
    /// The body's own personality face for the mood.
    case own
    case expression(Expression)
    /// Strokes someone drew themselves, in a unit square centered on the face (-0.5...0.5).
    case drawn([[CGPoint]])
}

public enum CharacterMood: Int, Hashable, Sendable {
    case waiting, holding, done
}

/// Everything needed to draw one character.
public struct CharacterSpec: Hashable, Sendable {
    public var body: BodyShape
    public var face: CharacterFace
    public var mood: CharacterMood
    public var paint: Ramp?
    public var paintAngle: CGFloat
    public var line: Color

    public init(
        body: BodyShape,
        face: CharacterFace = .own,
        mood: CharacterMood = .waiting,
        paint: Ramp?,
        paintAngle: CGFloat = 0.6,
        line: Color = Palette.ink
    ) {
        self.body = body
        self.face = face
        self.mood = mood
        self.paint = paint
        self.paintAngle = paintAngle
        self.line = line
    }

    var seed: Int {
        var hash = 7
        for scalar in "\(body.rawValue)\(mood.rawValue)\(face)".unicodeScalars {
            hash = (hash * 31 + Int(scalar.value)) % 100_000
        }
        return hash
    }
}

/// Points, anchors and arm poses for each body, ported from the round 10 board.
enum Anatomy {
    static func points(_ body: BodyShape, center: CGPoint, size s: CGFloat) -> [CGPoint] {
        let cx = center.x, cy = center.y
        switch body {
        case .bubble:
            var points: [CGPoint] = []
            for index in 0 ..< 30 {
                let a = CGFloat(index) / 30 * .pi * 2
                if a > 2.0, a < 2.5 {
                    if index == 11 { points.append(CGPoint(x: cx - s * 0.47, y: cy + s * 0.47)) }
                    continue
                }
                points.append(CGPoint(x: cx + cos(a) * s * 0.47 * (1 + 0.03 * sin(a * 3)), y: cy - s * 0.04 + sin(a) * s * 0.36))
            }
            return points
        case .heart:
            return (0 ..< 36).map { index in
                let a = CGFloat(index) / 36 * .pi * 2
                var x = 16 * pow(sin(a), 3)
                var y = -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a))
                let wobble = 1 + 0.08 * sin(a * 3 + 0.7) + 0.05 * sin(a * 5 + 2.1)
                if x < 0 {
                    x *= 1.2
                    if y < 0 { y *= 1.18 }
                } else {
                    x *= 0.86
                    if y < 0 { y *= 0.84 }
                }
                if y > 0 { x += y * 0.26 }
                if y > 14 { y += (y - 14) * 0.6 }
                let tilt: CGFloat = 0.12
                let rx = x * cos(tilt) - y * sin(tilt), ry = x * sin(tilt) + y * cos(tilt)
                return CGPoint(x: cx + rx * s * 0.029 * wobble, y: cy + ry * s * 0.029 * wobble + s * 0.05)
            }
        case .star:
            return (0 ..< 36).map { index in
                let a = CGFloat(index) / 36 * .pi * 2
                let radius = s * (0.27 + 0.25 * pow(abs(cos(2 * a)), 2.2)) * (1 + 0.04 * sin(a * 3))
                return CGPoint(x: cx + cos(a - 0.15) * radius, y: cy + sin(a - 0.15) * radius)
            }
        case .gift:
            let left = cx - s * 0.42, right = cx + s * 0.42, boxLeft = cx - s * 0.35, boxRight = cx + s * 0.35
            let top = cy - s * 0.3, lid = cy - s * 0.13, bottom = cy + s * 0.4
            return polygon([
                CGPoint(x: left, y: top), CGPoint(x: right, y: top + s * 0.01), CGPoint(x: right, y: lid),
                CGPoint(x: boxRight, y: lid), CGPoint(x: boxRight + s * 0.01, y: bottom),
                CGPoint(x: boxLeft, y: bottom + s * 0.01), CGPoint(x: boxLeft, y: lid), CGPoint(x: left, y: lid)
            ], per: 4)
        case .sun:
            return (0 ..< 24).map { index in
                let a = CGFloat(index) / 24 * .pi * 2
                let radius = s * 0.35 * (1 + 0.04 * sin(a * 3 + 1) + 0.02 * sin(a * 5))
                return CGPoint(x: cx + cos(a) * radius, y: cy + sin(a) * radius)
            }
        }
    }

    /// Where the face sits.
    static func faceAnchor(_ body: BodyShape, center: CGPoint, size s: CGFloat, mood: CharacterMood) -> CGPoint {
        switch body {
        case .bubble: CGPoint(x: center.x + s * 0.03, y: center.y - s * 0.08)
        case .heart: CGPoint(x: center.x - s * 0.02, y: center.y + s * 0.02)
        case .star: center
        case .gift: CGPoint(x: center.x, y: center.y + s * 0.11)
        case .sun: CGPoint(x: center.x + (mood == .waiting ? s * 0.06 : 0), y: center.y - s * 0.02)
        }
    }

    /// One arm: where it starts (× size), its angle, length and bend (× size).
    struct Arm {
        let x: CGFloat, y: CGFloat, angle: CGFloat, length: CGFloat, bend: CGFloat
        init(_ x: CGFloat, _ y: CGFloat, _ angle: CGFloat, _ length: CGFloat, _ bend: CGFloat) {
            self.x = x
            self.y = y
            self.angle = angle
            self.length = length
            self.bend = bend
        }
    }

    static func arms(_ body: BodyShape, mood: CharacterMood) -> [Arm] {
        let poses: [[Arm]] = switch body {
        case .bubble: [
                [Arm(0.44, 0.05, -1.0, 0.26, 0.06)],
                [Arm(0.44, 0.02, -1.3, 0.3, -0.05), Arm(-0.42, 0.1, 2.6, 0.14, 0.03)],
                [Arm(0.44, 0, -1.5, 0.32, 0.04), Arm(-0.44, 0, -1.7, 0.28, -0.05)]
            ]
        case .heart: [
                [Arm(0.4, 0.02, 1.0, 0.16, -0.05), Arm(-0.43, 0.02, 2.15, 0.16, 0.05)],
                [Arm(0.36, 0.05, -0.6, 0.2, 0.05), Arm(-0.38, 0.05, -2.5, 0.2, -0.05)],
                [Arm(0.42, -0.05, -1.2, 0.26, 0.05), Arm(-0.44, -0.05, -1.9, 0.26, -0.05)]
            ]
        case .star: [
                [Arm(0.36, 0.1, 0.2, 0.18, -0.05), Arm(-0.36, 0.12, 2.9, 0.16, 0.06)],
                [Arm(0.4, -0.05, -0.4, 0.24, 0.07), Arm(-0.4, -0.02, -2.8, 0.24, -0.07)],
                [Arm(0.38, -0.12, -1.1, 0.3, 0.06), Arm(-0.38, -0.12, -2.0, 0.3, -0.06)]
            ]
        case .gift: [
                [Arm(0.35, 0.14, 0.5, 0.16, -0.04), Arm(-0.35, 0.14, 2.6, 0.16, 0.05)],
                [Arm(0.35, 0.08, -0.2, 0.22, -0.05), Arm(-0.35, 0.08, 3.3, 0.22, 0.05)],
                [Arm(0.36, 0.04, -0.7, 0.26, 0.06), Arm(-0.36, 0.04, -2.45, 0.26, -0.06)]
            ]
        case .sun: [
                [Arm(0.33, 0.1, 0.6, 0.16, -0.04)],
                [Arm(-0.2, -0.22, -2.0, 0.12, -0.08), Arm(0.34, 0.08, 0.3, 0.18, -0.04)],
                [Arm(0.34, -0.05, -1.1, 0.27, 0.05), Arm(-0.34, -0.05, -2.0, 0.27, -0.05)]
            ]
        }
        return poses[mood.rawValue]
    }

    private static func polygon(_ corners: [CGPoint], per: Int) -> [CGPoint] {
        var out: [CGPoint] = []
        for index in corners.indices {
            let start = corners[index], end = corners[(index + 1) % corners.count]
            for step in 0 ..< per {
                let u = CGFloat(step) / CGFloat(per)
                out.append(CGPoint(x: start.x + (end.x - start.x) * u, y: start.y + (end.y - start.y) * u))
            }
        }
        return out
    }
}
