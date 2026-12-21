import SwiftUI

/// Named animations from the round 10 board's motion table (`docs/round10/board/src/r8.js`).
///
/// Views never hand-tune curves: pick a token and let it choose the Reduce Motion variant.
/// With Reduce Motion on, nothing moves or bounces; things fade instead, and the hold still fills
/// at its normal pace so finishing works the same.
public struct Motion: Hashable, Sendable {
    public let name: String
    /// When the step starts, from the start of the whole motion.
    public let delay: TimeInterval
    public let duration: TimeInterval
    /// Distance in points the step travels, if any. Zero with Reduce Motion.
    public let travel: CGFloat
    private let curve: Curve

    /// The animation for the current accessibility setting.
    public func animation(reduceMotion: Bool) -> Animation {
        reduceMotion ? reduced : standard
    }

    /// Travel for the current accessibility setting.
    public func travel(reduceMotion: Bool) -> CGFloat {
        reduceMotion ? 0 : travel
    }

    /// The full motion.
    public var standard: Animation { curve.animation(duration: duration).delay(delay) }

    /// The Reduce Motion variant: a short ease with no overshoot and no travel.
    public var reduced: Animation {
        switch curve {
        case .linearFill: curve.animation(duration: duration)
        default: .easeInOut(duration: min(duration, Self.reducedDuration))
        }
    }

    /// The longest a Reduce Motion fade lasts.
    public static let reducedDuration: TimeInterval = 0.2

    // MARK: swap.word

    /// The old onboarding word slides up and fades, 200 ms. The word sits in a fixed slot, one color.
    public static let swapWordOut = Motion("swap.word.out", 0, 0.2, travel: 14, .bezier(0.2, 0.9, 0.3, 1))
    /// The new word rises from 14 pt below, 360 ms.
    public static let swapWordIn = Motion("swap.word.in", 0, 0.36, travel: 14, .bezier(0.2, 0.9, 0.3, 1))

    // MARK: come.alive (1.1 s, inside out)

    /// Paint splashes in with a small swell, 0–330 ms.
    public static let comeAlivePaint = Motion("come.alive.paint", 0, 0.33, travel: 0, .bezier(0.33, 1, 0.68, 1))
    /// The outline draws itself, 240–600 ms.
    public static let comeAliveOutline = Motion("come.alive.outline", 0.24, 0.36, travel: 0, .bezier(0.33, 1, 0.68, 1))
    /// The face appears with a slight overshoot, 550–790 ms.
    public static let comeAliveFace = Motion("come.alive.face", 0.55, 0.24, travel: 0, .bezier(0.34, 1.36, 0.64, 1))
    /// Arms, rays and sparkles grow out, 730–1100 ms.
    public static let comeAliveLimbs = Motion("come.alive.limbs", 0.73, 0.37, travel: 0, .bezier(0.16, 1, 0.3, 1))

    // MARK: hold

    /// The "I did it" pebble fills while held, 1200 ms. Same pace with Reduce Motion.
    public static let holdFill = Motion("hold.fill", 0, 1.2, travel: 0, .linearFill(0.45, 0, 0.2, 1))
    /// After an 80 ms freeze, paint blooms from the pebble to the full screen, 900 ms.
    public static let holdBloom = Motion("hold.bloom", 0.08, 0.9, travel: 0, .bezier(0.16, 1, 0.3, 1))
    /// The character springs up as the bloom lands (response 0.5, damping 0.5).
    public static let holdSpring = Motion("hold.spring", 0.08, 0.5, travel: 0, .spring(response: 0.5, damping: 0.5))
    /// The bloom fades into Done after holding 1.2 s, 500 ms.
    public static let holdSettle = Motion("hold.settle", 2.18, 0.5, travel: 0, .bezier(0.16, 1, 0.3, 1))

    /// Every token.
    public static let all: [Motion] = [
        .swapWordOut, .swapWordIn,
        .comeAlivePaint, .comeAliveOutline, .comeAliveFace, .comeAliveLimbs,
        .holdFill, .holdBloom, .holdSpring, .holdSettle
    ]

    private init(_ name: String, _ delay: TimeInterval, _ duration: TimeInterval, travel: CGFloat, _ curve: Curve) {
        self.name = name
        self.delay = delay
        self.duration = duration
        self.travel = travel
        self.curve = curve
    }

    private enum Curve: Hashable, Sendable {
        case bezier(Double, Double, Double, Double)
        /// A progress fill: a bezier that is kept as is under Reduce Motion, because it conveys progress, not flourish.
        case linearFill(Double, Double, Double, Double)
        case spring(response: Double, damping: Double)

        func animation(duration: TimeInterval) -> Animation {
            switch self {
            case let .bezier(x1, y1, x2, y2), let .linearFill(x1, y1, x2, y2):
                .timingCurve(x1, y1, x2, y2, duration: duration)
            case let .spring(response, damping):
                .spring(response: response, dampingFraction: damping)
            }
        }
    }
}

public extension View {
    /// Animates changes to `value` with a Whims motion token, honoring Reduce Motion.
    func whimsAnimation(_ motion: Motion, value: some Equatable) -> some View {
        modifier(MotionModifier(motion: motion, value: value))
    }
}

private struct MotionModifier<Value: Equatable>: ViewModifier {
    let motion: Motion
    let value: Value
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.animation(motion.animation(reduceMotion: reduceMotion), value: value)
    }
}
