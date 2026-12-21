import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// First run: why a whim is worth doing, in six short steps, then today's whim. No account, no permissions.
struct OnboardingView: View {
    @Environment(AppModel.self) private var app
    @State private var step = 0
    @State private var info: InfoTopic?
    @State private var showingWidgetSteps = false
    private let steps = 6

    var body: some View {
        ZStack {
            Ground()
            VStack(spacing: 0) {
                ProgressSegments(count: steps, current: step)
                    .padding(.horizontal, Spacing.medium)
                    .padding(.top, Spacing.xSmall)
                HStack {
                    if let topic = InfoTopic(step: step) {
                        Button("About this", systemImage: "info.circle") { info = topic }
                            .labelStyle(.iconOnly)
                            .foregroundStyle(Palette.inkSecondary)
                    }
                    Spacer()
                    if step > 0 {
                        Button("Skip") { app.finishOnboarding() }
                            .whimsType(.bodyMedium)
                    }
                }
                .frame(height: 44)
                .padding(.horizontal, Spacing.medium)
                .foregroundStyle(Palette.ink)

                TabView(selection: $step) {
                    WhatAWhimIs().tag(0)
                    OtherPeople().tag(1)
                    You().tag(2)
                    Variety().tag(3)
                    Together().tag(4)
                    AddWidget().tag(5)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                bottomButtons
                    .padding(.horizontal, Spacing.xLarge)
                    .padding(.bottom, Spacing.small)
            }
        }
        .sensoryFeedback(.selection, trigger: step)
        .sheet(item: $info) { topic in InfoSheet(topic: topic) }
        .sheet(isPresented: $showingWidgetSteps, onDismiss: { app.finishOnboarding() }, content: {
            WidgetStepsSheet()
        })
    }

    @ViewBuilder private var bottomButtons: some View {
        if step == steps - 1 {
            VStack(spacing: Spacing.small) {
                Button { showingWidgetSteps = true } label: {
                    Text("Add the widget").whimsType(.bodyLarge).frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.glassProminent)
                .foregroundStyle(.white)
                Button("Not now") {
                    app.widgetSkippedInOnboarding = true
                    app.finishOnboarding()
                }
                .whimsType(.bodyMedium)
                .foregroundStyle(Palette.ink)
                .frame(height: 36)
            }
            .controlSize(.large)
        } else {
            Button {
                withAnimation(.easeInOut(duration: 0.35)) { step += 1 }
            } label: {
                Text("Next").whimsType(.bodyLarge).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.glass)
            .controlSize(.large)
            .foregroundStyle(Palette.ink)
            .padding(.bottom, 44)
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
                    .fill(Palette.ink.opacity(index <= current ? 0.85 : 0.15))
                    .frame(height: 3)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: current)
        .accessibilityElement()
        .accessibilityLabel("Step \(current + 1) of \(count)")
    }
}

/// Plays a one-time entrance the first time a step shows. Nothing loops except ambient motion.
private struct Entrance: ViewModifier {
    let delay: Double
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .scaleEffect(shown || reduceMotion ? 1 : 0.6)
            .onAppear {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.6).delay(delay)) { shown = true }
            }
    }
}

private extension View {
    func entrance(_ delay: Double = 0) -> some View { modifier(Entrance(delay: delay)) }
}

private struct Headline: View {
    let text: String

    var body: some View {
        Text(text)
            .whimsType(.title1)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 320)
    }
}

// MARK: Steps

private struct WhatAWhimIs: View {
    private let words = ["dare", "hello", "favor", "challenge", "adventure"]
    @State private var index = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Spacing.xxLarge) {
            Spacer()
            HStack(spacing: -6) {
                ForEach(Array(Kind.allCases.enumerated()), id: \.element) { offset, kind in
                    CharacterView(kind: kind, mood: .done)
                        .frame(width: 60, height: 60)
                        .offset(y: offset.isMultiple(of: 2) ? 0 : -14)
                        .entrance(Double(offset) * 0.12)
                }
            }
            VStack(spacing: 2) {
                Text("A whim is a small")
                // The word sits in its own fixed slot, so nothing around it moves.
                ZStack {
                    Text("adventure").hidden()
                    Text(words[index])
                        .font(Allo.font(.medium, size: 28, relativeTo: .title))
                        .id(index)
                        .transition(reduceMotion ? .opacity : .asymmetric(
                            insertion: .offset(y: 14).combined(with: .opacity),
                            removal: .offset(y: -14).combined(with: .opacity)
                        ))
                }
                .clipped()
                Text("that makes someone's day,\nincluding yours.")
            }
            .font(Allo.font(.regular, size: 28, relativeTo: .title))
            .tracking(-0.6)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .accessibilityElement()
            .accessibilityLabel("A whim is a small dare that makes someone's day, including yours.")
            Spacer()
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(reduceMotion ? 3 : 2.2))
                withAnimation(Motion.swapWordIn.animation(reduceMotion: reduceMotion)) {
                    index = (index + 1) % words.count
                }
            }
        }
    }
}

private struct OtherPeople: View {
    var body: some View {
        VStack(spacing: Spacing.xxLarge) {
            Spacer()
            HStack(alignment: .bottom, spacing: Spacing.xLarge) {
                VStack(spacing: Spacing.small) {
                    CharacterView(kind: .sayIt, mood: .waiting, boils: false, grey: true)
                        .frame(width: 84, height: 84)
                    Text("What you expect").whimsType(.caption).foregroundStyle(Palette.inkSecondary)
                }
                VStack(spacing: Spacing.small) {
                    CharacterView(kind: .reachOut, mood: .done)
                        .frame(width: 170, height: 170)
                        .entrance(0.25)
                    Text("How they feel").whimsType(.caption).foregroundStyle(Palette.ink)
                }
            }
            Headline(text: "People want to hear from you more than you think.")
            Spacer()
        }
    }
}

private struct You: View {
    @State private var drawn = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Spacing.xxLarge) {
            Spacer()
            ZStack(alignment: .topLeading) {
                ForkPaths()
                    .trim(from: 0, to: drawn || reduceMotion ? 1 : 0)
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                ForkPaths(lower: true)
                    .trim(from: 0, to: drawn || reduceMotion ? 1 : 0)
                    .stroke(Palette.inkTertiary, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 6]))
                CharacterView(kind: .stranger, mood: .done)
                    .frame(width: 76, height: 76)
                    .offset(x: 250, y: 4)
                    .opacity(drawn ? 1 : 0)
                Text("A day with a whim").whimsType(.caption).offset(x: 196, y: 92)
                CharacterView(kind: .stranger, mood: .waiting, boils: false, grey: true)
                    .frame(width: 44, height: 44)
                    .offset(x: 268, y: 160)
                Text("A regular day").whimsType(.caption).foregroundStyle(Palette.inkSecondary).offset(x: 222, y: 210)
            }
            .frame(width: 330, height: 230, alignment: .topLeading)
            .accessibilityHidden(true)
            Headline(text: "Small kind acts make your own day better, too.")
            Spacer()
        }
        .onAppear { withAnimation(.easeOut(duration: 1.1)) { drawn = true } }
    }
}

private struct ForkPaths: Shape {
    var lower = false

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let start = CGPoint(x: 10, y: rect.midY + 10)
        path.move(to: start)
        if lower {
            path.addCurve(to: CGPoint(x: 258, y: 180), control1: CGPoint(x: 120, y: start.y), control2: CGPoint(x: 180, y: 180))
        } else {
            path.addCurve(to: CGPoint(x: 262, y: 56), control1: CGPoint(x: 120, y: start.y), control2: CGPoint(x: 180, y: 60))
        }
        return path
    }
}

private struct Variety: View {
    var body: some View {
        VStack(spacing: Spacing.xxLarge) {
            Spacer()
            HStack(spacing: Spacing.xSmall) {
                ForEach(Array(Kind.allCases.enumerated()), id: \.element) { offset, kind in
                    CharacterView(kind: kind, mood: .done)
                        .frame(width: 60, height: 60)
                        .entrance(Double(offset) * 0.18)
                }
            }
            Headline(text: "Every morning, a new whim for everyone.")
            Spacer()
        }
    }
}

private struct Together: View {
    private let people = [FakeBackend.maya, FakeBackend.jordan, FakeBackend.sam, FakeBackend.priya, FakeBackend.alex]
    private let slots: [(CGFloat, CGFloat, CGFloat)] = [(-120, 30, 56), (90, -90, 46), (120, 90, 38), (140, 10, 52), (-90, -80, 44)]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Spacing.xxLarge) {
            Spacer()
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
                let time = context.date.timeIntervalSinceReferenceDate
                ZStack {
                    CharacterView(kind: .stranger, mood: .done).frame(width: 96, height: 96)
                    ForEach(Array(people.enumerated()), id: \.element.id) { index, person in
                        let (x, y, size) = slots[index]
                        FriendFace(size: size) { RefImage(ref: person.avatar) }
                            .offset(x: x + CGFloat(sin(time / 3 + Double(index))) * 6, y: y + CGFloat(cos(time / 3.5 + Double(index))) * 5)
                            .entrance(0.1 + Double(index) * 0.1)
                    }
                }
                .frame(height: 260)
            }
            .accessibilityHidden(true)
            VStack(spacing: Spacing.small) {
                Headline(text: "You're never doing it alone.")
                Text("41,208 people did today's whim")
                    .whimsType(.caption)
                    .foregroundStyle(Palette.inkSecondary)
            }
            Spacer()
        }
    }
}

private struct AddWidget: View {
    var body: some View {
        VStack(spacing: Spacing.xxLarge) {
            Spacer()
            WidgetMock()
                .entrance(0.1)
            Headline(text: "Keep your whim on your Home Screen.")
            Spacer()
        }
    }
}

/// A medium Home Screen widget, as it will look.
struct WidgetMock: View {
    var body: some View {
        let whim = Schedule.bundled.dailyWhims(for: WhimDay(now: .now)).main
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(WhimDay(now: .now).date.formatted(.dateTime.weekday(.wide)))
                    .whimsType(.caption)
                    .foregroundStyle(Palette.inkSecondary)
                Text(whim.text)
                    .whimsType(.title2)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: Spacing.small)
            CharacterView(kind: whim.kind, mood: .waiting)
                .frame(width: 64, height: 64)
        }
        .padding(Spacing.large)
        .frame(width: 330, height: 156, alignment: .topLeading)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 14, y: 4)
    }
}

// MARK: Sheets

enum InfoTopic: String, Identifiable {
    case people, you, variety, together

    var id: String { rawValue }

    init?(step: Int) {
        switch step {
        case 1: self = .people
        case 2: self = .you
        case 3: self = .variety
        case 4: self = .together
        default: return nil
        }
    }

    var title: String {
        switch self {
        case .people: "People want to hear from you more than you think."
        case .you: "Small kind acts lift the mood of the person doing them."
        case .variety: "Mixing up what you do keeps it working."
        case .together: "Everyone gets the same whim each day."
        }
    }

    var body: String {
        switch self {
        case .people:
            "In studies with thousands of people, those who sent a quick note or a thank-you guessed it would barely matter. "
                + "The people who got them were much happier than the senders expected."
        case .you:
            "A review of 27 studies found that doing small kind things lifts your own mood, not just the other person's."
        case .variety:
            "Doing the same kind act again and again wears off. Changing what you do each day keeps the lift."
        case .together:
            "It's easier to say hello to a stranger when you know your friends are doing the same today. "
                + "That's why everyone gets one shared whim."
        }
    }
}

private struct InfoSheet: View {
    let topic: InfoTopic

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text(topic.title).whimsType(.title2)
            Text(topic.body).whimsType(.bodyLarge)
            Text("Sources are in Settings, under References.")
                .whimsType(.caption)
                .foregroundStyle(Palette.inkSecondary)
        }
        .foregroundStyle(Palette.ink)
        .padding(Spacing.xLarge)
        .presentationDetents([.height(330)])
        .presentationDragIndicator(.visible)
    }
}

struct WidgetStepsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.large) {
            Text("Add it in three steps").whimsType(.title2)
            ForEach(Array([
                "Touch and hold an empty spot on your Home Screen.",
                "Tap Edit, then Add Widget.",
                "Search for Whims and pick a size."
            ].enumerated()), id: \.offset) { index, line in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                    Text("\(index + 1)")
                        .whimsType(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Palette.ink, in: Circle())
                    Text(line).whimsType(.bodyLarge)
                }
            }
            Button { dismiss() } label: {
                Text("Got it").whimsType(.bodyLarge).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.glassProminent)
            .foregroundStyle(.white)
            .controlSize(.large)
        }
        .foregroundStyle(Palette.ink)
        .padding(Spacing.xLarge)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

/// From onboarding into the first whim: the date, the character comes alive, the whim, then Today.
struct FirstWhimSplash: View {
    @Environment(AppModel.self) private var app
    @State private var shown = false

    var body: some View {
        let today = WhimDay(now: .now)
        let whim = Schedule.bundled.dailyWhims(for: today).main
        ZStack {
            Ground()
            VStack(spacing: Spacing.large) {
                Text(today.longTitle).whimsType(.bodyMedium).foregroundStyle(Palette.inkSecondary)
                CharacterView(kind: whim.kind, mood: .waiting)
                    .frame(width: 132, height: 132)
                    .scaleEffect(shown ? 1 : 0.3)
                    .opacity(shown ? 1 : 0)
                Text(whim.text)
                    .whimsType(.whim)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 270)
                    .opacity(shown ? 1 : 0)
                    .offset(y: shown ? 0 : 14)
            }
            .foregroundStyle(Palette.ink)
        }
        .task {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.55).delay(0.2)) { shown = true }
            try? await Task.sleep(for: .seconds(2.2))
            app.enterApp()
        }
    }
}
