import SwiftUI
import WhimsCore
import WhimsUI

/// 5. Everyone gets the same whim. A slowly turning sphere of people's characters fades in while
/// the count climbs, then a few of those people's notes fly out of it and land in front.
struct TogetherStep: View {
    let height: CGFloat
    @State private var start = Date.now
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let total = 41208

    var body: some View {
        ZStack(alignment: .top) {
            TimelineView(.animation(minimumInterval: 1.0 / 60, paused: reduceMotion)) { timeline in
                let elapsed = reduceMotion ? 10 : timeline.date.timeIntervalSince(start)
                // The sphere bleeds past the screen edges without widening the layout.
                Color.clear
                    .overlay {
                        CharacterSphere(elapsed: elapsed)
                            .frame(width: 460, height: 460)
                    }
                    .overlay { Postcards(elapsed: elapsed) }
                    .frame(maxWidth: .infinity)
                    .frame(height: 420)
                    .padding(.top, max(30, height * 0.05))
            }
            VStack(spacing: 6) {
                CountUp(target: Self.total, start: start)
                Text("people did today's whim.\nYou're never doing it alone.")
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, max(36, height * 0.06) + 420)
        }
        .foregroundStyle(Palette.ink)
        .onAppear { start = .now }
    }
}

/// The number climbs fast then settles, in a fixed-width slot so nothing around it moves.
private struct CountUp: View {
    let target: Int
    let start: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { timeline in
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
/// Drawn as Canvas symbols so it stays smooth at 60fps.
private struct CharacterSphere: View {
    let elapsed: Double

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
                guard let symbol = context.resolveSymbol(id: index % Self.looks.count) else { continue }
                let side = 34 * size * (0.45 + 0.6 * near)
                var layer = context
                layer.opacity = (0.18 + 0.82 * near) * appear
                layer.draw(symbol, in: CGRect(x: position.x - side / 2, y: position.y - side / 2, width: side, height: side))
            }
        } symbols: {
            ForEach(Array(Self.looks.enumerated()), id: \.offset) { index, look in
                CharacterView(kind: look.0, mood: .done, feeling: look.1, boils: false)
                    .frame(width: 48, height: 48)
                    .tag(index)
            }
        }
        .scaleEffect(0.9 + 0.1 * (1 - pow(1 - appear, 3)))
        .accessibilityHidden(true)
    }
}

/// Three people's notes fly out of the sphere and land in front of it, then drift.
private struct Postcards: View {
    let elapsed: Double

    private struct Card {
        let photo: String
        let face: String
        let who: String
        let line: String
        let kind: Kind
        let feeling: FeelingPreset
        let source: CGSize
        let landing: CGSize
        let angle: Double
        let width: CGFloat
    }

    private static let cards: [Card] = [
        Card(
            photo: "n_thanks",
            face: "a_ana",
            who: "Ana · Lagos",
            line: "Thanked my bus driver.",
            kind: .sayIt,
            feeling: .giddy,
            source: CGSize(width: -60, height: -90),
            landing: CGSize(width: -96, height: -70),
            angle: -7,
            width: 124
        ),
        Card(
            photo: "n_flowers",
            face: "a_nina",
            who: "Nina · Lisbon",
            line: "Flowers for the front desk.",
            kind: .share,
            feeling: .proud,
            source: CGSize(width: 90, height: -40),
            landing: CGSize(width: 100, height: -20),
            angle: 6,
            width: 116
        ),
        Card(
            photo: "n_coffee",
            face: "a_leo",
            who: "Leo · Toronto",
            line: "Paid for the next coffee.",
            kind: .wander,
            feeling: .lucky,
            source: CGSize(width: 10, height: 60),
            landing: CGSize(width: -14, height: 96),
            angle: -3,
            width: 132
        )
    ]

    var body: some View {
        ZStack {
            ForEach(Array(Self.cards.enumerated()), id: \.offset) { index, card in
                let begin = 1.5 + Double(index) * 0.32
                let raw = min(1, max(0, (elapsed - begin) / 0.9))
                let landed = spring(raw)
                let drift = sin((elapsed + Double(index) * 1.7) * 0.9) * 3 * min(1, max(0, elapsed - begin - 0.9))
                postcard(card)
                    .scaleEffect(0.2 + 0.8 * landed)
                    .rotationEffect(.degrees(card.angle * landed))
                    .offset(
                        x: card.source.width + (card.landing.width - card.source.width) * landed,
                        y: card.source.height + (card.landing.height - card.source.height) * landed + drift
                    )
                    .opacity(min(1, raw * 3))
                    .shadow(color: Color(red: 0.08, green: 0.1, blue: 0.2).opacity(0.16 * raw), radius: 16, y: 10)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Notes from people who did today's whim, like Ana in Lagos who thanked her bus driver.")
    }

    /// A light spring: overshoots a touch, then settles.
    private func spring(_ time: Double) -> Double {
        guard time < 1 else { return 1 }
        return 1 - exp(-6 * time) * cos(9 * time)
    }

    private func postcard(_ card: Card) -> some View {
        Image(card.photo)
            .resizable()
            .scaledToFill()
            .frame(width: card.width, height: card.width * 1.18)
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) {
                Text(card.line)
                    .font(Allo.font(.medium, size: 13, relativeTo: .footnote))
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 10)
                    .padding(.bottom, 10)
                    .padding(.trailing, 18)
            }
            .overlay(alignment: .topLeading) {
                HStack(spacing: 5) {
                    Image(card.face)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 18, height: 18)
                        .clipShape(Circle())
                        .accessibilityHidden(true)
                    Text(card.who)
                        .font(Allo.font(.regular, size: 11, relativeTo: .caption2))
                        .foregroundStyle(.white)
                }
                .padding(.leading, 3)
                .padding(.trailing, 8)
                .padding(.vertical, 3)
                .background(.black.opacity(0.32), in: .capsule)
                .padding(7)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(alignment: .bottomTrailing) {
                CharacterView(kind: card.kind, mood: .done, feeling: card.feeling, boils: false)
                    .frame(width: 46, height: 46)
                    .offset(x: 18, y: 14)
            }
    }
}
