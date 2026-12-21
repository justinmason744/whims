import SwiftUI
import WhimsUI

/// Watercolor flooding the screen from the bottom, where the hold was: a few soft, off-register
/// washes that grow at slightly different speeds, then settle into a pale, even wash to write on.
struct WatercolorFill: View {
    let filled: Bool
    let ramp: Ramp

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let reach = hypot(size.width, size.height) * 1.25
            let origin = CGPoint(x: size.width / 2, y: size.height * 0.9)
            ZStack {
                // Paper first, so nothing underneath shows through once it has filled.
                Color(red: 0.985, green: 0.985, blue: 0.99)
                ForEach(Array(Self.washes.enumerated()), id: \.offset) { _, wash in
                    Ellipse()
                        .fill(color(wash.tone).opacity(wash.alpha))
                        .frame(width: reach * wash.scale, height: reach * wash.scale * 0.8)
                        .rotationEffect(.degrees(wash.angle))
                        .position(x: size.width * wash.x, y: size.height * 1.02)
                        .blur(radius: 50)
                }
            }
            // The flood: a soft-edged circle growing out of the hold, like a drop of paint spreading.
            .mask {
                Circle()
                    .frame(width: reach * 2, height: reach * 2)
                    .scaleEffect(filled ? 1 : 0.03)
                    .position(origin)
                    .blur(radius: filled ? 40 : 12)
            }
            .animation(.smooth(duration: 0.8), value: filled)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private struct Wash {
        let x: CGFloat
        let scale: CGFloat
        let angle: Double
        let tone: Int
        let alpha: Double
    }

    private static let washes: [Wash] = [
        Wash(x: 0.5, scale: 1.1, angle: 0, tone: 0, alpha: 0.9),
        Wash(x: 0.25, scale: 0.6, angle: -18, tone: 1, alpha: 0.35),
        Wash(x: 0.78, scale: 0.5, angle: 24, tone: 1, alpha: 0.28),
        Wash(x: 0.5, scale: 0.34, angle: 8, tone: 2, alpha: 0.14)
    ]

    private func color(_ tone: Int) -> Color {
        switch tone {
        case 0: ramp.wash
        case 1: ramp.soft
        default: ramp.mid
        }
    }
}
