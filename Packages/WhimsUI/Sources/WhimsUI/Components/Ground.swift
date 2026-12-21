import SwiftUI

/// The app ground: a minimal cool-grey mesh, close to white, never flat.
public struct Ground: View {
    /// 0...1: how much of the hold paint glows in from the edges.
    var holdGlow: Double

    public init(holdGlow: Double = 0) {
        self.holdGlow = holdGlow
    }

    public var body: some View {
        let ramp = Palette.ground
        ZStack {
            MeshGradient(
                width: 3,
                height: 3,
                points: [
                    [0, 0], [0.5, 0], [1, 0],
                    [0, 0.5], [0.62, 0.42], [1, 0.5],
                    [0, 1], [0.5, 1], [1, 1]
                ],
                colors: [
                    ramp.soft, ramp.wash, ramp.mid,
                    ramp.wash, ramp.wash, ramp.soft,
                    ramp.mid, ramp.soft, ramp.wash
                ]
            )
            if holdGlow > 0 {
                HoldGlow(amount: holdGlow)
            }
        }
        .ignoresSafeArea()
    }
}

/// The hold paint creeping in from the screen edges while "I did it" is held.
private struct HoldGlow: View {
    let amount: Double

    var body: some View {
        let ramp = Palette.hold
        Rectangle()
            .fill(.clear)
            .overlay {
                RoundedRectangle(cornerRadius: 60, style: .continuous)
                    .stroke(ramp.mid, lineWidth: 120)
                    .blur(radius: 50)
                    .opacity(amount)
            }
            .overlay(ramp.soft.opacity(amount * 0.35))
            .allowsHitTesting(false)
    }
}

#Preview {
    Ground(holdGlow: 0.5)
}
