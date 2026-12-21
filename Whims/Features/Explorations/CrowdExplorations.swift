#if DEBUG
import SwiftUI
import WhimsCore
import WhimsUI

/// A seeded field of tiny characters, packed like a crowd seen from far away.
struct CharacterField: View {
    var count = 140
    var minSize: CGFloat = 20
    var maxSize: CGFloat = 34

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(0 ..< count, id: \.self) { index in
                    let spot = Self.spot(index, in: proxy.size, min: minSize, max: maxSize)
                    CharacterView(
                        kind: Kind.allCases[index % Kind.allCases.count],
                        mood: .done,
                        feeling: index % 4 == 0 ? FeelingPreset.allCases[index % FeelingPreset.allCases.count] : nil,
                        boils: index % 9 == 0
                    )
                    .frame(width: spot.size, height: spot.size)
                    .position(spot.point)
                }
            }
        }
    }

    static func spot(_ index: Int, in size: CGSize, min: CGFloat, max: CGFloat) -> (point: CGPoint, size: CGFloat) {
        // A jittered grid keeps them evenly packed without lining up.
        let columns = 11
        let column = index % columns
        let row = index / columns
        let cellWidth = size.width / CGFloat(columns)
        let cellHeight = cellWidth * 0.9
        let random = { (salt: Int) -> CGFloat in
            let value = sin(Double(index * 127 + salt * 311)) * 43758.5453
            return CGFloat(value - value.rounded(.down))
        }
        let x = (CGFloat(column) + 0.5 + (random(1) - 0.5) * 0.7 + (row.isMultiple(of: 2) ? 0 : 0.5)) * cellWidth
        let y = (CGFloat(row) + 0.5 + (random(2) - 0.5) * 0.6) * cellHeight
        return (CGPoint(x: x, y: y), min + (max - min) * random(3))
    }
}

/// Fades a crowd out at its edges so it reads as going on past the screen.
struct EdgeFade: ViewModifier {
    func body(content: Content) -> some View {
        content.mask {
            RadialGradient(colors: [.black, .black, .clear], center: .center, startRadius: 40, endRadius: 230)
        }
    }
}

// MARK: - A. The count is the picture: a crowd too big to fit, the number set big

struct CrowdCount: View {
    var body: some View {
        VStack(spacing: 0) {
            CharacterField()
                .modifier(EdgeFade())
                .frame(height: 440)
                .padding(.top, 70)
            VStack(spacing: 8) {
                Text("41,208")
                    .font(.custom("AlloWhimsDisplay-Medium", size: 64))
                    .tracking(-2.4)
                    .monospacedDigit()
                Text("people did today's whim.\nYou're never doing it alone.")
                    .whimsType(.bodyLarge)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Palette.ink.opacity(0.7))
            }
            Spacer()
        }
        .foregroundStyle(Palette.ink)
    }
}

// MARK: - B. Postcards: real notes from strangers, fanned out

struct CrowdPostcards: View {
    private struct Card {
        let photo: String
        let face: String
        let name: String
        let place: String
        let line: String
        let kind: Kind
        let angle: Double
        let offset: CGSize
    }

    private let cards: [Card] = [
        Card(
            photo: "n_picnic",
            face: "a_nina",
            name: "Nina",
            place: "Lisbon",
            line: "Asked the new guy to lunch.",
            kind: .stranger,
            angle: -9,
            offset: CGSize(width: -54, height: -10)
        ),
        Card(
            photo: "n_street",
            face: "a_leo",
            name: "Leo",
            place: "Toronto",
            line: "Held the door for six people.",
            kind: .wander,
            angle: 8,
            offset: CGSize(width: 58, height: -2)
        ),
        Card(
            photo: "n_thanks",
            face: "a_ana",
            name: "Ana",
            place: "Lagos",
            line: "Thanked my bus driver out loud.",
            kind: .sayIt,
            angle: -2,
            offset: CGSize(width: 0, height: 30)
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                ForEach(Array(cards.enumerated()), id: \.offset) { _, card in
                    postcard(card)
                        .rotationEffect(.degrees(card.angle))
                        .offset(card.offset)
                }
            }
            .frame(height: 470)
            .padding(.top, 70)
            VStack(spacing: 10) {
                Text("You're never doing it alone.").whimsType(.whim)
                Text("Thousands of people get the same whim each day, in cities everywhere.")
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink.opacity(0.7))
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            Spacer()
        }
        .foregroundStyle(Palette.ink)
    }

    private func postcard(_ card: Card) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(card.photo)
                .resizable()
                .scaledToFill()
                .frame(width: 196, height: 196)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            Text(card.line).whimsType(.bodyMedium).lineLimit(2)
            HStack(spacing: 6) {
                FriendFace(size: 22) { Image(card.face).resizable().scaledToFill() }
                Text("\(card.name), \(card.place)").whimsType(.caption).foregroundStyle(Palette.ink.opacity(0.6))
                Spacer(minLength: 0)
                CharacterView(kind: card.kind, mood: .done, boils: false).frame(width: 28, height: 28)
            }
        }
        .padding(12)
        .frame(width: 220)
        .background(.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 18, y: 8)
    }
}

// MARK: - C. Live: today's whim in the middle, people checking in around it as it happens

struct CrowdLive: View {
    private let rows: [(String, String, String, Kind)] = [
        ("a_maya", "Maya", "Brooklyn · just now", .stranger),
        ("a_theo", "Theo", "Melbourne · 2 min ago", .stranger),
        ("a_ana", "Ana", "Lagos · 3 min ago", .stranger),
        ("a_leo", "Leo", "Toronto · 5 min ago", .stranger),
        ("a_nina", "Nina", "Lisbon · 6 min ago", .stranger),
        ("a_sam", "Sam", "Austin · 8 min ago", .stranger),
        ("a_jordan", "Jordan", "Seoul · 9 min ago", .stranger)
    ]

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 14) {
                CharacterView(kind: .stranger, mood: .done).frame(width: 120, height: 96)
                Text("Compliment a stranger.").whimsType(.title2)
            }
            .padding(.top, 96)
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    HStack(spacing: 12) {
                        FriendFace(size: 36) { Image(row.0).resizable().scaledToFill() }
                        VStack(alignment: .leading, spacing: 1) {
                            Text("\(row.1) did it").whimsType(.bodyLarge)
                            Text(row.2).whimsType(.caption).foregroundStyle(Palette.ink.opacity(0.5))
                        }
                        Spacer()
                        CharacterView(kind: row.3, mood: .done, feeling: FeelingPreset.allCases[index % 6], boils: false)
                            .frame(width: 34, height: 34)
                    }
                    .padding(.vertical, 8)
                    .opacity(1 - Double(index) * 0.13)
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 26)
            .mask(LinearGradient(colors: [.black, .black, .clear], startPoint: .top, endPoint: .bottom))
            .frame(height: 250, alignment: .top)
            .clipped()
            .padding(.bottom, 24)
            VStack(spacing: 8) {
                Text("You're never doing it alone.").whimsType(.whim)
                Text("Every few seconds, someone somewhere does today's whim.")
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink.opacity(0.7))
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            Spacer()
        }
        .foregroundStyle(Palette.ink)
    }
}

// MARK: - D. Names: a wall of first names, a few lit up, the crowd behind them

struct CrowdNames: View {
    private static let names = [
        "Maya", "Kofi", "Lena", "Ravi", "Ines", "Tom", "Aiko", "Sam", "Nadia", "Joe", "Priya", "Luca",
        "Zoe", "Omar", "Ana", "Felix", "Mei", "Theo", "Sara", "Kai", "Noor", "Ben", "Yara", "Leo",
        "Ivy", "Dev", "Rosa", "Eli", "Hana", "Max", "Ama", "Jon", "Lea", "Ari", "Nina", "Tariq",
        "Elena", "Kemi", "Paul", "Uma", "Hugo", "Chloe", "Ji-woo", "Marco", "Lily", "Sol", "Ada", "Finn"
    ]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                FlowNames(names: Self.names)
                    .padding(.horizontal, 16)
                CharacterView(kind: .stranger, mood: .done, reveal: true)
                    .frame(width: 150, height: 120)
                    .background {
                        Ellipse().fill(Palette.ground.wash).blur(radius: 24).frame(width: 240, height: 180)
                    }
            }
            .frame(height: 470)
            .clipped()
            .modifier(EdgeFade())
            .padding(.top, 70)
            VStack(spacing: 10) {
                Text("You're never doing it alone.").whimsType(.whim)
                Text("41,208 people did today's whim. Maya, Kofi and Lena were first.")
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink.opacity(0.7))
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            Spacer()
        }
        .foregroundStyle(Palette.ink)
    }
}

private struct FlowNames: View {
    let names: [String]

    var body: some View {
        WrapLayout(spacing: 10, lineSpacing: 6) {
            ForEach(Array(names.enumerated()), id: \.offset) { index, name in
                Text(name)
                    .font(.custom("AlloWhimsDisplay-Regular", size: index % 5 == 0 ? 30 : 24))
                    .foregroundStyle(Palette.ink.opacity(index % 7 == 0 ? 0.85 : 0.22))
            }
        }
    }
}

/// Lays children out left to right, wrapping like words.
struct WrapLayout: Layout {
    var spacing: CGFloat
    var lineSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        return CGSize(width: width, height: arrange(subviews, width: width).height)
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        for (index, point) in arrange(subviews, width: bounds.width).points.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (points: [CGPoint], height: CGFloat) {
        var points: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var line: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                x = 0
                y += line + lineSpacing
                line = 0
            }
            points.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            line = max(line, size.height)
        }
        return (points, y + line)
    }
}
#endif
