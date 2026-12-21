import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// One whim in the pager: its character comes to life each time you land on it.
struct WhimPage: View {
    let whim: Whim
    let isCurrent: Bool
    let mood: CharacterView.Mood
    let blooming: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 28) {
            CharacterView(kind: whim.kind, mood: mood, reveal: isCurrent)
                .frame(width: 190, height: 160)
                .opacity(isCurrent ? 1 : 0)
                .scaleEffect(blooming && !reduceMotion ? 1.18 : 1)
                .animation(Motion.holdSpring.standard, value: blooming)
            Text(whim.text)
                .whimsType(.whim)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
                .frame(height: 100, alignment: .top)
        }
        .containerRelativeFrame(.horizontal)
        .scrollTransition(.interactive, axis: .horizontal) { content, phase in
            content
                .opacity(1 - abs(phase.value) * 0.9)
                .blur(radius: abs(phase.value) * 6)
        }
    }
}

/// Tomorrow's whim, still a pencil sketch with its face hidden, until it opens.
struct LockedPage: View {
    let isCurrent: Bool
    let unlock: Date

    var body: some View {
        VStack(spacing: 28) {
            ZStack {
                CharacterView(kind: .wander, mood: .waiting, grey: true, painted: false, reveal: isCurrent)
                    .opacity(isCurrent ? 0.45 : 0)
                Image(systemName: "lock.fill")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Palette.ink.opacity(0.55))
                    .offset(y: 54)
                    .opacity(isCurrent ? 1 : 0)
            }
            .frame(width: 190, height: 160)
            Text("Tomorrow's whim")
                .whimsType(.whim)
                .foregroundStyle(Palette.ink.opacity(0.4))
                .frame(height: 100, alignment: .top)
        }
        .containerRelativeFrame(.horizontal)
        .scrollTransition(.interactive, axis: .horizontal) { content, phase in
            content
                .opacity(1 - abs(phase.value) * 0.9)
                .blur(radius: abs(phase.value) * 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Tomorrow's whim opens \(unlock.formatted(.dateTime.weekday(.wide).hour().minute()))")
    }
}

/// Fixed-size dots under the whim: they never change height between pages.
struct PageDots: View {
    let count: Int
    let selected: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0 ..< count, id: \.self) { index in
                Circle()
                    .fill(Palette.ink.opacity(index == selected ? 0.85 : 0.2))
                    .frame(width: 6, height: 6)
            }
        }
        .frame(height: 6)
        .animation(.easeInOut(duration: 0.2), value: selected)
        .accessibilityHidden(true)
    }
}

/// Friends who are done today drift around the character, above the whim. Never over text.
struct OrbitFaces: View {
    let people: [Person]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Centers relative to the top-center of a 220-tall band that holds only the character.
    private let slots: [(CGFloat, CGFloat, CGFloat)] = [
        (-138, 58, 50), (134, 40, 46), (150, 150, 40), (-152, 160, 42), (0, -6, 0)
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            ZStack(alignment: .top) {
                Color.clear
                ForEach(Array(people.prefix(4).enumerated()), id: \.element.id) { index, person in
                    let (x, y, size) = slots[index]
                    let drift = reduceMotion ? 0 : CGFloat(sin(time / 3 + Double(index) * 1.7)) * 5
                    FriendFace(size: size) { RefImage(ref: person.avatar) }
                        .offset(x: x + drift, y: y + CGFloat(cos(time / 3.4 + Double(index))) * (reduceMotion ? 0 : 4))
                        .accessibilityLabel("\(person.name) did it")
                }
            }
        }
    }
}

/// The paint bloom after the hold: from the pebble to the whole screen, then settles.
struct Bloom: View {
    @State private var grown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let ramp = Palette.hold
        GeometryReader { proxy in
            Circle()
                .fill(RadialGradient(
                    colors: [ramp.soft, ramp.mid.opacity(0.7), ramp.wash],
                    center: .center,
                    startRadius: 0,
                    endRadius: 500
                ))
                .frame(width: 120, height: 120)
                .scaleEffect(grown ? (reduceMotion ? 1 : 16) : 0.4)
                .opacity(grown ? 0.9 : 0)
                .position(x: proxy.size.width / 2, y: proxy.size.height - 120)
                .blur(radius: 20)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(Motion.holdBloom.animation(reduceMotion: reduceMotion)) { grown = true }
        }
        .transition(.opacity.animation(.easeOut(duration: 0.5)))
    }
}
