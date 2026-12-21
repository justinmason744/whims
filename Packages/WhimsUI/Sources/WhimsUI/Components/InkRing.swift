import SwiftUI

/// A hand-drawn circle whose wobble depends on `seed`. Changing the seed "redraws" the line.
public struct WobblyCircle: Shape {
    var seed: Int
    var wobble: CGFloat

    public init(seed: Int = 0, wobble: CGFloat = 0.035) {
        self.seed = seed
        self.wobble = wobble
    }

    public func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let steps = 48
        let phaseA = Double(seed % 7) * 0.9
        let phaseB = Double(seed % 5) * 1.3
        var path = Path()
        for index in 0 ... steps {
            let angle = Double(index) / Double(steps) * 2 * .pi
            let noise = sin(angle * 3 + phaseA) * 0.6 + sin(angle * 5 + phaseB) * 0.4
            let reach = radius * (1 + wobble * CGFloat(noise))
            let point = CGPoint(x: center.x + reach * CGFloat(cos(angle)), y: center.y + reach * CGFloat(sin(angle)))
            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

/// A friend's face: a 1:1 photo in a circle, wrapped in a boiling ink ring. Never a white outline.
public struct FriendFace<Photo: View>: View {
    let size: CGFloat
    let photo: Photo
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(size: CGFloat, @ViewBuilder photo: () -> Photo) {
        self.size = size
        self.photo = photo()
    }

    public var body: some View {
        let lineWidth = min(2.5, max(1.5, size / 22))
        let face = photo
            .frame(width: size - lineWidth * 2, height: size - lineWidth * 2)
            .clipShape(Circle())

        if reduceMotion {
            face.overlay(WobblyCircle(seed: 1).stroke(Palette.ink, lineWidth: lineWidth).frame(width: size, height: size))
                .frame(width: size, height: size)
        } else {
            TimelineView(.periodic(from: .now, by: 1.0 / 6)) { context in
                let seed = Int(context.date.timeIntervalSinceReferenceDate * 6) % 3
                face.overlay(
                    WobblyCircle(seed: seed)
                        .stroke(Palette.ink, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                        .frame(width: size, height: size)
                )
                .frame(width: size, height: size)
            }
        }
    }
}

#Preview {
    FriendFace(size: 56) { Color.orange }
}
