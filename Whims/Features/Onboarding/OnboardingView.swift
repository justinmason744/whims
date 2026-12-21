import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// First run: why a whim is worth doing, in six short steps, then today's whim. No account, no permissions.
///
/// Slow on purpose: each step's picture plays once when the step opens, and Next wakes up a
/// beat later so people read before they tap.
struct OnboardingView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = 0
    @State private var canAdvance = false
    @State private var info: InfoTopic?
    @State private var showingWidgetSteps = false
    private let steps = 6

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                Ground()
                Group {
                    switch step {
                    case 0: WhatAWhimIs(height: proxy.size.height)
                    case 1: OtherPeople(height: proxy.size.height)
                    case 2: DayWithAWhim(height: proxy.size.height)
                    case 3: Variety(height: proxy.size.height)
                    case 4: Together(height: proxy.size.height)
                    default: AddWidget(height: proxy.size.height)
                    }
                }
                .id(step)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(x: reduceMotion ? 0 : 28)),
                    removal: .opacity.combined(with: .offset(x: reduceMotion ? 0 : -28))
                ))
                header
                VStack {
                    Spacer()
                    bottomButtons
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: step)
        .task(id: step) {
            canAdvance = false
            try? await Task.sleep(for: .seconds(reduceMotion ? 0.4 : 1.1))
            withAnimation(.easeOut(duration: 0.4)) { canAdvance = true }
        }
        .sheet(item: $info) { topic in InfoSheet(topic: topic) }
        .sheet(isPresented: $showingWidgetSteps, onDismiss: { app.finishOnboarding() }, content: {
            WidgetStepsSheet()
        })
    }

    private var header: some View {
        VStack(spacing: 0) {
            ProgressSegments(count: steps, current: step)
                .padding(.horizontal, 24)
                .padding(.top, 8)
            HStack {
                if let topic = InfoTopic(step: step) {
                    Button("About the research", systemImage: "info.circle") { info = topic }
                        .labelStyle(.iconOnly)
                        .font(.system(size: 20))
                        .foregroundStyle(Palette.inkTertiary)
                        .frame(width: 44, height: 44)
                }
                Spacer()
                if step > 0 {
                    Button("Skip") { app.finishOnboarding() }
                        .whimsType(.bodyLarge)
                        .foregroundStyle(Palette.ink)
                        .frame(height: 44)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 2)
        }
    }

    @ViewBuilder private var bottomButtons: some View {
        if step == steps - 1 {
            VStack(spacing: 4) {
                Button { showingWidgetSteps = true } label: {
                    Text("Add the widget").whimsType(.bodyLarge).frame(maxWidth: .infinity).frame(height: 40)
                }
                .buttonStyle(.glassProminent)
                .foregroundStyle(.white)
                Button("Not now") {
                    app.widgetSkippedInOnboarding = true
                    app.finishOnboarding()
                }
                .whimsType(.bodyLarge)
                .foregroundStyle(Palette.ink)
                .frame(height: 40)
            }
            .controlSize(.large)
            .disabled(!canAdvance)
            .opacity(canAdvance ? 1 : 0.4)
        } else {
            Button {
                withAnimation(.easeInOut(duration: 0.6)) { step += 1 }
            } label: {
                Text("Next").whimsType(.bodyLarge).frame(maxWidth: .infinity).frame(height: 40)
            }
            .buttonStyle(.glass)
            .controlSize(.large)
            .foregroundStyle(Palette.ink)
            .disabled(!canAdvance)
            .opacity(canAdvance ? 1 : 0.4)
            .padding(.bottom, 32)
        }
    }
}

private struct ProgressSegments: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0 ..< count, id: \.self) { index in
                Capsule()
                    .fill(index <= current ? Palette.ink : Palette.ink.opacity(0.14))
                    .frame(height: 3)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: current)
        .accessibilityElement()
        .accessibilityLabel("Step \(current + 1) of \(count)")
    }
}

/// The headline every research step shares, at the board's height (548 of 852).
private struct Headline: View {
    let text: String
    let height: CGFloat

    var body: some View {
        Text(text)
            .whimsType(.whim)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity)
            .padding(.top, height * 0.6)
    }
}

/// change together in fixed slots, so nothing reflows.
private struct WhatAWhimIs: View {
    let height: CGFloat
    @State private var index = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let words: [(String, Kind)] = [
        ("dare", .stranger), ("hello", .reachOut), ("favor", .share), ("compliment", .sayIt), ("adventure", .wander)
    ]

    var body: some View {
        let (word, kind) = Self.words[index]
        VStack(spacing: 0) {
            (Text("A ") + Text("whim").foregroundStyle(Palette.ink) + Text(" is a small"))
                .whimsType(.title1)
                .foregroundStyle(Palette.ink.opacity(0.7))
            ZStack {
                CharacterView(kind: kind, reveal: true)
                    .id(kind)
                    .transition(.opacity.animation(.easeOut(duration: 0.16)))
            }
            .frame(width: 200, height: 150)
            .padding(.top, 14)
            ZStack {
                Text(word)
                    .font(Allo.font(.medium, size: 30, relativeTo: .title))
                    .tracking(-0.66)
                    .foregroundStyle(Color(red: 0.02, green: 0.02, blue: 0.03))
                    .id(word)
                    .transition(.asymmetric(
                        insertion: .offset(y: 14).combined(with: .opacity)
                            .animation(.timingCurve(0.2, 0.9, 0.3, 1, duration: 0.36).delay(0.2)),
                        removal: .offset(y: -14).combined(with: .opacity).animation(.timingCurve(0.5, 0, 0.75, 0, duration: 0.2))
                    ))
            }
            .frame(height: 56)
            .clipped()
            Text("that makes someone's day, including yours.")
                .whimsType(.title1)
                .foregroundStyle(Palette.ink.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, height * 0.25)
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(3.2))
                index = (index + 1) % Self.words.count
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("A whim is a small dare, hello, favor, compliment or adventure that makes someone's day, including yours.")
    }
}

/// 2. You expect a shrug; they light up. Both pools grow in once.
private struct OtherPeople: View {
    let height: CGFloat
    @State private var sparks = 0.0

    var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { box in
                let width = box.size.width
                ZStack(alignment: .topLeading) {
                    ZStack {
                        PaintPool(Palette.greyPaint)
                        CharacterView(kind: .sayIt, mood: .holding, grey: true, painted: false)
                            .padding(26)
                    }
                    .frame(width: 120, height: 120)
                    .offset(x: 6, y: 340 - 60 - 120)
                    .growIn(0.3)
                    ZStack {
                        PaintPool(Palette.ramp(for: .reachOut))
                        CharacterView(kind: .reachOut, mood: .done, painted: false).padding(12)
                        InkSparks(grow: sparks).frame(width: 244, height: 244)
                    }
                    .frame(width: 196, height: 196)
                    .offset(x: width - 196 - 18, y: 340 - 52 - 196)
                    .growIn(1.1, duration: 1.1)
                    Text("You expect a shrug")
                        .whimsType(.bodyMedium).fontWeight(.medium)
                        .foregroundStyle(Palette.ink.opacity(0.55))
                        .frame(width: 140)
                        .offset(x: 0, y: 340 - 24)
                        .growIn(0.5, duration: 0.6, from: 1, rise: 6)
                    Text("They light up")
                        .whimsType(.bodyMedium).fontWeight(.medium)
                        .foregroundStyle(Palette.ink)
                        .frame(width: 196)
                        .offset(x: width - 196 - 18, y: 340 - 24)
                        .growIn(1.6, duration: 0.6, from: 1, rise: 6)
                }
            }
            .padding(.horizontal, 20)
            .visualBox(340, screen: height)
            Headline(text: "People want to hear from you more than you think.", height: height)
        }
        .task {
            try? await Task.sleep(for: .seconds(1.9))
            withAnimation(.spring(duration: 0.6, bounce: 0.4)) { sparks = 1 }
        }
    }
}

/// 3. Two paths draw out from the left: a day with a whim climbs, a regular day sags.
private struct DayWithAWhim: View {
    let height: CGFloat
    @State private var drawn = 0.0
    @State private var ends = false

    private static let up: [UnitPoint] = [
        UnitPoint(x: 0.087, y: 0.56), UnitPoint(x: 0.28, y: 0.538), UnitPoint(x: 0.46, y: 0.44),
        UnitPoint(x: 0.62, y: 0.33), UnitPoint(x: 0.74, y: 0.26)
    ]
    private static let down: [UnitPoint] = [
        UnitPoint(x: 0.087, y: 0.56), UnitPoint(x: 0.3, y: 0.593), UnitPoint(x: 0.48, y: 0.7),
        UnitPoint(x: 0.62, y: 0.76), UnitPoint(x: 0.72, y: 0.79)
    ]

    var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { box in
                let size = box.size
                ZStack(alignment: .topLeading) {
                    InkPath(Self.down, progress: drawn, width: 3.2, color: Palette.ink.opacity(0.3))
                    InkPath(Self.up, progress: drawn, width: 4)
                    if ends {
                        CharacterView(kind: .sayIt, mood: .holding, grey: true, painted: false)
                            .frame(width: 66, height: 66)
                            .position(x: size.width * 0.82, y: size.height * 0.82)
                            .opacity(0.6)
                            .transition(.opacity.animation(.easeOut(duration: 0.5)))
                        CharacterView(kind: .stranger, mood: .done, reveal: true)
                            .frame(width: 104, height: 104)
                            .position(x: size.width * 0.84, y: size.height * 0.2)
                    }
                    Text("A day with a whim")
                        .whimsType(.bodyMedium).fontWeight(.medium)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 22)
                        .offset(y: size.height * 0.367)
                        .opacity(ends ? 1 : 0)
                    Text("A regular day")
                        .whimsType(.bodyMedium).fontWeight(.medium)
                        .foregroundStyle(Palette.ink.opacity(0.55))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 22)
                        .offset(y: size.height * 0.917)
                        .opacity(ends ? 1 : 0)
                }
            }
            .visualBox(360, screen: height)
            Headline(text: "Small kind acts make your own day better, too.", height: height)
        }
        .foregroundStyle(Palette.ink)
        .task {
            try? await Task.sleep(for: .seconds(0.3))
            withAnimation(.timingCurve(0.33, 1, 0.68, 1, duration: 1.6)) { drawn = 1 }
            try? await Task.sleep(for: .seconds(1.36))
            withAnimation(.easeOut(duration: 0.5)) { ends = true }
        }
    }
}

/// 4. New characters step up one at a time; the same gift box, repeated, fades out step by step.
private struct Variety: View {
    let height: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { box in
                let unit = box.size.width / 353
                ZStack(alignment: .topLeading) {
                    ForEach(Array(Kind.allCases.enumerated()), id: \.offset) { index, kind in
                        CharacterView(kind: kind, mood: index == 4 ? .done : .waiting)
                            .frame(width: 70 * unit, height: 70 * unit)
                            .offset(x: CGFloat(4 + index * 68) * unit, y: CGFloat(90 + (index % 2) * 10))
                            .growIn(0.3 + Double(index) * 0.3, duration: 0.7, from: 0.8, rise: 14)
                    }
                    ForEach(0 ..< 5, id: \.self) { index in
                        FadingGift(index: index)
                            .frame(width: 70 * unit, height: 70 * unit)
                            .offset(x: CGFloat(4 + index * 68) * unit, y: CGFloat(240 + index * 5))
                    }
                    Text("The same thing every day")
                        .whimsType(.bodyMedium).fontWeight(.medium)
                        .foregroundStyle(Palette.ink.opacity(0.55))
                        .frame(maxWidth: .infinity)
                        .offset(y: 326)
                }
            }
            .padding(.horizontal, 20)
            .visualBox(340, screen: height)
            Headline(text: "Every morning, a new whim for everyone.", height: height)
        }
    }
}

private struct FadingGift: View {
    let index: Int
    @State private var faded = false

    var body: some View {
        CharacterView(kind: .share, painted: index <= 2)
            .opacity(faded ? 1 - Double(index) * 0.2 : 1)
            .task {
                try? await Task.sleep(for: .seconds(0.6 + Double(index) * 0.3))
                withAnimation(.easeOut(duration: 0.8)) { faded = true }
            }
    }
}

/// 5. Everyone, same whim: friends' faces and characters orbit today's character.
private struct Together: View {
    let height: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Orbiter {
        enum Face { case photo(String), character(Kind) }
        let face: Face
        let size: CGFloat
        let angle: Double
        let radiusX: CGFloat
        let radiusY: CGFloat
        let speed: Double
    }

    private static let orbiters: [Orbiter] = [
        Orbiter(face: .photo("a_maya"), size: 52, angle: 0.1, radiusX: 112, radiusY: 104, speed: 1),
        Orbiter(face: .character(.reachOut), size: 30, angle: 0.55, radiusX: 168, radiusY: 140, speed: 0.5),
        Orbiter(face: .photo("a_jordan"), size: 40, angle: 1.0, radiusX: 150, radiusY: 132, speed: 1.2),
        Orbiter(face: .character(.sayIt), size: 34, angle: 1.55, radiusX: 104, radiusY: 128, speed: 0.6),
        Orbiter(face: .photo("a_sam"), size: 46, angle: 2.35, radiusX: 160, radiusY: 120, speed: 0.9),
        Orbiter(face: .character(.share), size: 28, angle: 2.9, radiusX: 120, radiusY: 96, speed: 0.7),
        Orbiter(face: .photo("a_priya"), size: 56, angle: 3.5, radiusX: 168, radiusY: 140, speed: 1.1),
        Orbiter(face: .character(.wander), size: 32, angle: 4.2, radiusX: 130, radiusY: 140, speed: 0.5),
        Orbiter(face: .photo("a_alex"), size: 38, angle: 4.75, radiusX: 108, radiusY: 116, speed: 0.8),
        Orbiter(face: .character(.stranger), size: 30, angle: 5.5, radiusX: 164, radiusY: 134, speed: 0.6)
    ]

    var body: some View {
        ZStack(alignment: .top) {
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                ZStack {
                    ForEach(Array(Self.orbiters.enumerated()), id: \.offset) { index, orbiter in
                        let angle = orbiter.angle + time * 0.12 * orbiter.speed
                        face(orbiter)
                            .offset(x: cos(angle) * orbiter.radiusX, y: sin(angle) * orbiter.radiusY * 0.92)
                            .growIn(0.2 + Double(index) * 0.12, duration: 0.7, from: 0.3)
                    }
                    CharacterView(kind: .stranger, reveal: true, revealDelay: 0.2)
                        .frame(width: 152, height: 112)
                }
                .frame(maxWidth: .infinity)
            }
            .visualBox(330, screen: height)
            VStack(spacing: 10) {
                Text("You're never doing it alone.")
                    .whimsType(.whim)
                Text("41,208 people did today's whim")
                    .whimsType(.bodyMedium)
                    .foregroundStyle(Palette.ink.opacity(0.62))
            }
            .multilineTextAlignment(.center)
            .padding(.top, height * 0.62)
        }
        .foregroundStyle(Palette.ink)
    }

    @ViewBuilder private func face(_ orbiter: Orbiter) -> some View {
        switch orbiter.face {
        case let .photo(name):
            FriendFace(size: orbiter.size) { Image(name).resizable().scaledToFill() }
        case let .character(kind):
            FriendFace(size: orbiter.size) {
                ZStack {
                    Color.white.opacity(0.5)
                    CharacterView(kind: kind, mood: .done, boils: false).padding(2)
                }
            }
        }
    }
}

/// 6. The widget, on a real-looking phone held straight on.
private struct AddWidget: View {
    let height: CGFloat
    /// How much of the phone shows: less on short screens so the headline always fits.
    private var phoneVisible: CGFloat { min(424, height * 0.52) }

    var body: some View {
        ZStack(alignment: .top) {
            // The top of the phone, fading into the ground before the headline.
            AngledPhone()
                .padding(.horizontal, 40)
                .frame(height: phoneVisible, alignment: .top)
                .clipped()
                .mask(LinearGradient(
                    stops: [.init(color: .black, location: 0.7), .init(color: .clear, location: 1)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .padding(.top, 42)
                .growIn(0.2, duration: 1.2, from: 0.96, rise: 36)
            Headline(text: "Keep your whim on your Home Screen.", height: (phoneVisible + 76) / 0.6)
        }
    }
}
