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
/// How people's notes sit over the crowd. Four directions for Justin to pick from
/// (launch with -whims.postStyle hero|pair|drift|wall); hero is the default.
enum PostStyle: String {
    case hero, pair, drift, wall
    static var current: PostStyle { PostStyle(rawValue: UserDefaults.standard.string(forKey: "whims.postStyle") ?? "") ?? .hero }
}

private struct PostNote {
    let photo: String
    let line: String

    static let all: [PostNote] = [
        PostNote(photo: "n_thanks", line: "Thanked my bus driver by name."),
        PostNote(photo: "n_flowers", line: "Flowers for the front desk."),
        PostNote(photo: "n_coffee", line: "Paid for the next coffee."),
        PostNote(photo: "n_picnic", line: "Shared lunch with the new guy."),
        PostNote(photo: "n_books", line: "Left a note in a library book."),
        PostNote(photo: "n_sunset", line: "Called my grandma on the walk home."),
        PostNote(photo: "n_street", line: "Gave directions and walked her there."),
        PostNote(photo: "n_sandwich", line: "Made an extra sandwich for Sam.")
    ]
}

/// A photo with its line printed over the bottom, the way a person posted it.
private struct NotePhoto: View {
    let note: PostNote
    var size: CGSize
    var textSize: CGFloat = 15

    var body: some View {
        Image(note.photo)
            .resizable()
            .accessibilityHidden(true)
            .scaledToFill()
            .frame(width: size.width, height: size.height)
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .init(x: 0.5, y: 0.45), endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) {
                Text(note.line)
                    .font(Allo.font(.medium, size: textSize, relativeTo: .footnote))
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .padding(textSize * 0.8)
            }
            .clipShape(RoundedRectangle(cornerRadius: Radius.small, style: .continuous))
    }
}

private struct Postcards: View {
    let elapsed: Double
    private let style = PostStyle.current

    var body: some View {
        // Everything arrives together once the count has settled: one calm fade and a short lift.
        let appear = min(1, max(0, (elapsed - 1.7) / 1.0))
        let eased = appear * appear * (3 - 2 * appear)
        Group {
            switch style {
            case .hero: hero
            case .pair: pair
            case .drift: drift
            case .wall: wall
            }
        }
        .opacity(eased)
        .offset(y: 10 * (1 - eased))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Notes from people who did today's whim, like someone who thanked their bus driver by name.")
    }

    /// A: one big square note at a time, crossfading through the day's notes.
    private var hero: some View {
        let period = 3.2
        let shown = max(0, elapsed - 1.7)
        let index = Int(shown / period) % PostNote.all.count
        return ZStack {
            ForEach(Array(PostNote.all.enumerated()), id: \.offset) { i, note in
                NotePhoto(note: note, size: CGSize(width: 236, height: 236), textSize: 17)
                    .opacity(i == index ? 1 : 0)
                    .blur(radius: i == index ? 0 : 8)
            }
        }
        .animation(.smooth(duration: 0.9), value: index)
    }

    /// B: two tall notes side by side, big enough to read.
    private var pair: some View {
        HStack(spacing: 10) {
            NotePhoto(note: PostNote.all[0], size: CGSize(width: 150, height: 210))
            NotePhoto(note: PostNote.all[1], size: CGSize(width: 150, height: 210))
                .offset(y: 28)
        }
    }

    /// C: an endless, slow ribbon of notes sliding past, fading at both edges.
    private var drift: some View {
        let width: CGFloat = 168
        let gap: CGFloat = 10
        let span = (width + gap) * CGFloat(PostNote.all.count)
        let shift = CGFloat((max(0, elapsed - 1.7) * 22).truncatingRemainder(dividingBy: Double(span)))
        return HStack(spacing: gap) {
            ForEach(0 ..< PostNote.all.count * 2, id: \.self) { i in
                NotePhoto(note: PostNote.all[i % PostNote.all.count], size: CGSize(width: width, height: 224))
            }
        }
        .offset(x: span / 2 - shift)
        .frame(width: 400)
        .mask(LinearGradient(stops: [
            .init(color: .clear, location: 0), .init(color: .black, location: 0.18),
            .init(color: .black, location: 0.82), .init(color: .clear, location: 1)
        ], startPoint: .leading, endPoint: .trailing))
    }

    /// D: a calm 3 by 3 wall of small notes over the crowd, one brightening at a time.
    private var wall: some View {
        let lit = Int(max(0, elapsed - 1.7) / 2.4) % 9
        return Grid(horizontalSpacing: 6, verticalSpacing: 6) {
            ForEach(0 ..< 3, id: \.self) { row in
                GridRow {
                    ForEach(0 ..< 3, id: \.self) { col in
                        let i = row * 3 + col
                        Image(PostNote.all[i % PostNote.all.count].photo)
                            .resizable()
                            .accessibilityHidden(true)
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .saturation(i == lit ? 1 : 0.35)
                            .overlay(Color.white.opacity(i == lit ? 0 : 0.45))
                            .overlay(alignment: .bottom) {
                                if i == lit {
                                    LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)
                                }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .overlay(alignment: .bottomLeading) {
                                if i == lit {
                                    Text(PostNote.all[i % PostNote.all.count].line)
                                        .font(Allo.font(.medium, size: 12, relativeTo: .caption))
                                        .foregroundStyle(.white)
                                        .lineLimit(3)
                                        .padding(6)
                                        .transition(.opacity)
                                }
                            }
                    }
                }
            }
        }
        .animation(.smooth(duration: 0.8), value: lit)
    }
}
