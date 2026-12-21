import SwiftUI

/// The app ground: a minimal cool-grey mesh, close to white, never flat.
public struct Ground: View {
    /// 0...1: how much of the hold paint glows in from the edges.
    var holdGlow: Double

    public init(holdGlow: Double = 0) {
        self.holdGlow = holdGlow
    }

    public var body: some View {
        ZStack {
            MeshGradient(width: 4, height: 4, points: Self.points, colors: Self.colors)
            Grain.image
                .resizable(resizingMode: .tile)
                .blendMode(.multiply)
                .opacity(0.07)
            if holdGlow > 0 {
                HoldGlow(amount: holdGlow)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private static let points: [SIMD2<Float>] = (0 ..< 16).map { index in
        SIMD2(Float(index % 4) / 3, Float(index / 4) / 3)
    }

    /// The board's mesh: the ramp laid at an angle with a light ribbon crossing it (pal.js, mesh.js).
    static let colors: [Color] = {
        let ramp = Palette.ground.hexes
        let angle = 0.9
        let dx = cos(angle), dy = sin(angle)
        return (0 ..< 16).map { index in
            let x = Double(index % 4), y = Double(index / 4)
            let u = x / 3 - 0.5, v = y / 3 - 0.5
            var t = 0.5 + (u * dx + v * dy) * 1.05 + 0.16 * sin(x * 1.7 + y * 2.3 + angle * 3)
            let ribbon = exp(-pow((u * dy - v * dx) - 0.08, 2) / 0.05)
            t = t * (1 - 0.55 * ribbon) + 0.98 * 0.55 * ribbon
            return color(in: ramp, at: t)
        }
    }()

    private static func color(in ramp: [UInt32], at position: Double) -> Color {
        let t = min(0.9999, max(0, position)) * Double(ramp.count - 1)
        let index = Int(t), fraction = t - Double(index)
        func channel(_ hex: UInt32, _ shift: UInt32) -> Double { Double((hex >> shift) & 0xFF) / 255 }
        let a = ramp[index], b = ramp[index + 1]
        return Color(
            .sRGB,
            red: channel(a, 16) + (channel(b, 16) - channel(a, 16)) * fraction,
            green: channel(a, 8) + (channel(b, 8) - channel(a, 8)) * fraction,
            blue: channel(a, 0) + (channel(b, 0) - channel(a, 0)) * fraction
        )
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
