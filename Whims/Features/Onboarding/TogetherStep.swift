import SwiftUI
import WhimsCore
import WhimsUI

/// 5. Everyone gets the same whim. A slowly turning sphere of people's characters fades in while
/// the count climbs, then a few of those people's notes fly out of it and land in front.
struct TogetherStep: View {
    @State private var start = Date.now
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let total = 41208

    var body: some View {
        StepLayout(design: CGSize(width: 360, height: 400)) {
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                let elapsed = reduceMotion ? 10 : timeline.date.timeIntervalSince(start)
                // The sphere bleeds past the picture's edges without widening the layout.
                Color.clear
                    .overlay {
                        CharacterSphere(elapsed: elapsed)
                            .frame(width: 460, height: 460)
                            .mask(RadialGradient(
                                colors: [.white, .white, .white.opacity(0.35)], center: .center, startRadius: 0, endRadius: 230
                            ))
                    }
                    .overlay { Postcards(elapsed: elapsed) }
            }
        } words: {
            VStack(spacing: 0) {
                CountUp(target: Self.total, start: start)
                Text("people did today's whim.")
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink.opacity(0.6))
            }
        }
        .onAppear { start = .now }
    }
}

/// The number climbs fast then settles, in a fixed-width slot so nothing around it moves.
private struct CountUp: View {
    let target: Int
    let start: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let progress = reduceMotion ? 1 : min(1, max(0, (timeline.date.timeIntervalSince(start) - 0.2) / 1.8))
            let eased = 1 - pow(1 - progress, 3)
            Text(Int(Double(target) * eased).formatted())
                .font(Allo.font(.medium, size: 60, relativeTo: .largeTitle))
                .tracking(-2.2)
                .monospacedDigit()
        }
        .accessibilityLabel("\(target.formatted()) people")
    }
}

/// About 150 characters on a slowly turning sphere: near ones big and clear, far ones small and faint.
/// Each look is painted once into a bitmap, then the Canvas only places bitmaps, so it holds 60fps+.
private struct CharacterSphere: View {
    let elapsed: Double
    @State private var sprites: [Image] = []
    @Environment(\.displayScale) private var displayScale

    private static let count = 230
    private static let looks: [(Kind, FeelingPreset?)] = Kind.allCases.flatMap { kind in
        [(kind, nil), (kind, FeelingPreset.allCases[Kind.allCases.firstIndex(of: kind)! % FeelingPreset.allCases.count])]
    }

    /// Evenly spread points on a unit sphere (a Fibonacci spiral), each with a size of its own.
    private struct Point { let x: Double, y: Double, z: Double, size: Double }
    private struct Placed { let index: Int, position: CGPoint, depth: Double, size: Double }

    private static let points: [Point] = (0 ..< count).map { index in
        let y = 1 - (Double(index) + 0.5) / Double(count) * 2
        let radius = (1 - y * y).squareRoot()
        let theta = Double(index) * 2.399963
        let size = 0.7 + 0.6 * abs(sin(Double(index) * 12.9898))
        return Point(x: cos(theta) * radius, y: y, z: sin(theta) * radius, size: size)
    }

    var body: some View {
        let appear = min(1, elapsed / 1.1)
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let sphere = min(size.width, size.height) / 2 * 0.9
            let spin = elapsed * 0.16
            let tilt = 0.32
            var placed: [Placed] = []
            for (index, point) in Self.points.enumerated() {
                let x = point.x * cos(spin) + point.z * sin(spin)
                let z0 = -point.x * sin(spin) + point.z * cos(spin)
                let y = point.y * cos(tilt) - z0 * sin(tilt)
                let z = point.y * sin(tilt) + z0 * cos(tilt)
                placed.append(Placed(
                    index: index,
                    position: CGPoint(x: center.x + x * sphere, y: center.y + y * sphere),
                    depth: z,
                    size: point.size
                ))
            }
            for item in placed.sorted(by: { $0.depth < $1.depth }) {
                let (index, position, depth, size) = (item.index, item.position, item.depth, item.size)
                let near = (depth + 1) / 2
                guard !sprites.isEmpty else { continue }
                let sprite = sprites[index % sprites.count]
                let side = 34 * size * (0.45 + 0.6 * near)
                var layer = context
                // The back of the sphere sinks into the ground.
                layer.opacity = (0.04 + 0.96 * pow(near, 1.8)) * appear
                layer.draw(sprite, in: CGRect(x: position.x - side / 2, y: position.y - side / 2, width: side, height: side))
            }
        }
        .scaleEffect(0.9 + 0.1 * (1 - pow(1 - appear, 3)))
        .onAppear(perform: paintSprites)
        .accessibilityHidden(true)
    }
}

@MainActor
private extension CharacterSphere {
    func paintSprites() {
        guard sprites.isEmpty else { return }
        sprites = Self.looks.compactMap { look in
            let renderer = ImageRenderer(
                content: CharacterView(kind: look.0, mood: .done, feeling: look.1, boils: false)
                    .frame(width: 48, height: 48)
            )
            renderer.scale = displayScale
            return renderer.uiImage.map { Image(uiImage: $0) }
        }
    }
}

/// Three people's notes fly out of the sphere and land in front of it, then drift.
private struct Postcards: View {
    let elapsed: Double

    private struct Card {
        let photo: String
        let line: String
    }

    private static let cards: [Card] = [
        Card(photo: "n_thanks", line: "Thanked my bus driver."),
        Card(photo: "n_flowers", line: "Flowers for the front desk."),
        Card(photo: "n_coffee", line: "Paid for the next coffee.")
    ]

    var body: some View {
        // All three arrive together once the count has settled: one calm fade and a short lift.
        let appear = min(1, max(0, (elapsed - 1.7) / 0.9))
        let eased = appear * appear * (3 - 2 * appear)
        HStack(spacing: 8) {
            ForEach(Array(Self.cards.enumerated()), id: \.offset) { _, card in
                postcard(card)
            }
        }
        .opacity(eased)
        .offset(y: 12 * (1 - eased))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Notes from people who did today's whim, like someone who thanked their bus driver.")
    }

    /// The photo with its line written over it.
    private func postcard(_ card: Card) -> some View {
        Image(card.photo)
            .resizable()
            .scaledToFill()
            .frame(width: 112, height: 150)
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [.clear, .black.opacity(0.5)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) {
                Text(card.line)
                    .font(Allo.font(.medium, size: 13, relativeTo: .footnote))
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .padding(10)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityHidden(true)
    }
}
