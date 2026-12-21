import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// One whim in the pager: its character comes to life each time you land on it.
struct WhimPage: View {
    let whim: Whim
    let isCurrent: Bool
    let mood: CharacterView.Mood
    var hold: Double = 0
    let blooming: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 28) {
            CharacterView(kind: whim.kind, mood: mood, reveal: isCurrent)
                // Swells smoothly with the hold instead of only snapping between poses.
                .scaleEffect(1 + hold * 0.08)
                .animation(.smooth(duration: 0.3), value: hold)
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
            VStack(spacing: 6) {
                Text("Tomorrow's whim")
                    .whimsType(.whim)
                Text("Opens \(unlock.formatted(.dateTime.weekday(.wide))) at \(unlock.formatted(.dateTime.hour()))")
                    .font(FeedType.meta())
            }
            .foregroundStyle(Palette.ink)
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
    /// The pager's swipe, -0.5...0.5 between pages: faces get blown the other way and spring back.
    var wind: CGFloat = 0
    /// The hold, 0...1: faces lean in toward the character as it fills.
    var hold: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Centers relative to the top-center of a 220-tall band that holds only the character.
    private let slots: [(CGFloat, CGFloat, CGFloat)] = [
        (-138, 58, 50), (134, 40, 46), (150, 150, 40), (-152, 160, 42), (0, -6, 0)
    ]

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            ZStack(alignment: .top) {
                Color.clear
                ForEach(Array(people.prefix(4).enumerated()), id: \.element.id) { index, person in
                    let (x, y, size) = slots[index]
                    let drift = reduceMotion ? 0 : CGFloat(sin(time / 3 + Double(index) * 1.7)) * 5
                    let bob = reduceMotion ? 0 : CGFloat(cos(time / 3.4 + Double(index))) * 4
                    // Smaller faces are lighter and get blown further.
                    let gust = reduceMotion ? 0 : -wind * (150 - size * 1.6)
                    let lean = reduceMotion ? 0 : CGFloat(hold) * -x * 0.12
                    FriendFace(size: size) { RefImage(ref: person.avatar) }
                        .rotationEffect(.degrees(Double(-wind) * 22))
                        .offset(x: x + drift + gust + lean, y: y + bob)
                        .animation(.spring(response: 0.55, dampingFraction: 0.55).delay(Double(index) * 0.03), value: wind)
                        .animation(.smooth(duration: 0.4), value: hold)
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

/// The whim you've scrolled into, floating under the bar on a wash of the ground: its character and
/// the whole whim, centered, so you always know what the notes below are about.
struct PinnedWhimTitle: View {
    let pinned: PinnedWhim

    var body: some View {
        HStack(spacing: 10) {
            CharacterView(kind: pinned.whim.kind, mood: .done, boils: false)
                .frame(width: 40, height: 40)
            Text(pinned.whim.text)
                .font(FeedType.whim)
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.xLarge)
        .frame(maxWidth: .infinity)
        .padding(.top, 22)
        .padding(.bottom, 12)
        .background {
            // Solid behind the words, then a short fade into the feed below them.
            VStack(spacing: 0) {
                Color(white: 0.975)
                LinearGradient(colors: [Color(white: 0.975), Color(white: 0.975).opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 28)
            }
            .padding(.top, -60)
            .padding(.bottom, -28)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(pinned.label): \(pinned.whim.text)")
    }
}
