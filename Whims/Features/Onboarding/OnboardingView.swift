import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// First run: why a whim is worth doing, in five short steps, then today's whim. No account, no permissions.
///
/// Slow on purpose: each step's picture plays once when the step opens, and Next wakes up a
/// beat later so people read before they tap.
struct OnboardingView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Tours can start on a later step with `-whims.onboardingStep N`.
    @State private var step = UserDefaults.standard.integer(forKey: "whims.onboardingStep")
    @State private var canAdvance = false
    @State private var info: InfoTopic?
    @State private var showingWidgetSteps = false
    private let steps = 5

    var body: some View {
        GeometryReader { _ in
            ZStack(alignment: .top) {
                Ground()
                Group {
                    switch step {
                    case 0: WhatAWhimIs()
                    case 1: OtherPeople()
                    case 2: DayWithAWhim()
                    case 3: TogetherStep()
                    default: AddWidget()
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
                    Button("Skip") {
                        if step == steps - 1 { app.widgetSkippedInOnboarding = true }
                        app.finishOnboarding()
                    }
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink)
                    .frame(height: 44)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 2)
        }
    }

    /// One main action per step. Skipping lives in the top corner, so there is no "Not now" here.
    private var bottomButtons: some View {
        Group {
            if step == steps - 1 {
                Button { showingWidgetSteps = true } label: { primaryLabel("Add the widget") }
                    .buttonStyle(.glassProminent)
                    .foregroundStyle(.white)
            } else {
                Button {
                    withAnimation(.easeInOut(duration: 0.6)) { step += 1 }
                } label: { primaryLabel("Next") }
                    .buttonStyle(.glass)
                    .foregroundStyle(Palette.ink)
            }
        }
        .controlSize(.large)
        .disabled(!canAdvance)
        .opacity(canAdvance ? 1 : 0.4)
        .padding(.bottom, 32)
    }

    private func primaryLabel(_ title: String) -> some View {
        Text(title).whimsType(.bodyLarge).frame(maxWidth: .infinity).frame(height: 40)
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
/// 1. "Every day, one small ___ that makes someone's day. Yours too." The word and its character
/// change together, the word in a fixed slot so nothing reflows.
private struct WhatAWhimIs: View {
    @State private var index = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let words: [(String, Kind)] = [
        ("hello", .reachOut), ("compliment", .sayIt), ("favor", .share), ("dare", .stranger), ("adventure", .wander)
    ]

    var body: some View {
        let (word, kind) = Self.words[index]
        StepLayout(design: CGSize(width: 260, height: 260)) {
            ZStack {
                CharacterView(kind: kind, reveal: true)
                    .id(kind)
                    .transition(.blurFade)
            }
            .frame(width: 240, height: 240)
        } words: {
            // One size throughout, like every other step; the changing word is the only ink at full strength.
            VStack(spacing: 0) {
                Text("Every day, one small")
                    .foregroundStyle(Palette.ink.opacity(0.5))
                ZStack {
                    Text(word)
                        .fontWeight(.medium)
                        .id(word)
                        .transition(.blurFade)
                }
                .frame(maxWidth: .infinity)
                Text("that makes someone's day.")
                    .foregroundStyle(Palette.ink.opacity(0.5))
            }
            .whimsType(.whim)
            .multilineTextAlignment(.center)
        }
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(3.4))
                withAnimation(.smooth(duration: 0.7)) { index = (index + 1) % Self.words.count }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Every day, one small hello, compliment, favor, dare or adventure that makes someone's day. Yours too.")
    }
}

/// 2. Low on the left, what you picture: a shrug. Then, rising into place above it, what you get.
private struct OtherPeople: View {
    @State private var sparks = 0.0

    var body: some View {
        StepLayout(design: CGSize(width: 340, height: 330)) {
            ZStack(alignment: .topLeading) {
                VStack(spacing: 10) {
                    ZStack {
                        PaintPool(Palette.greyPaint)
                        CharacterView(kind: .sayIt, mood: .holding, grey: true, painted: false).padding(24)
                    }
                    .frame(width: 112, height: 112)
                    Text("You picture a shrug.")
                        .whimsType(.bodyMedium)
                        .foregroundStyle(Palette.ink.opacity(0.5))
                }
                .frame(width: 150)
                .offset(x: 0, y: 186)
                .rise(0.3)
                VStack(spacing: 10) {
                    ZStack {
                        PaintPool(Palette.ramp(for: .reachOut))
                        CharacterView(kind: .reachOut, mood: .done, painted: false).padding(12)
                        InkSparks(grow: sparks).frame(width: 236, height: 236).opacity(sparks)
                    }
                    .frame(width: 188, height: 188)
                    Text("You get a grin.")
                        .whimsType(.bodyMedium)
                }
                .frame(width: 200)
                .offset(x: 140, y: 0)
                .rise(1.1, distance: 36)
            }
            .frame(width: 340, height: 330, alignment: .topLeading)
        } words: {
            StepHeadline(text: "People want to hear from you more than you think.")
        }
        .task {
            try? await Task.sleep(for: .seconds(1.8))
            withAnimation(.smooth(duration: 0.8)) { sparks = 1 }
        }
    }
}

/// 3. Two paths draw out from the left: a day with a whim climbs, a regular day sags.
private struct DayWithAWhim: View {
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
        StepLayout(design: CGSize(width: 353, height: 340)) {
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
                        .whimsType(.bodyMedium)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 22)
                        .offset(y: size.height * 0.367)
                        .opacity(ends ? 1 : 0)
                    Text("A regular day")
                        .whimsType(.bodyMedium)
                        .foregroundStyle(Palette.ink.opacity(0.5))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 22)
                        .offset(y: size.height * 0.917)
                        .opacity(ends ? 1 : 0)
                }
            }
        } words: {
            StepHeadline(text: "Small kind acts make your own day better, too.")
        }
        .task {
            try? await Task.sleep(for: .seconds(0.3))
            withAnimation(.timingCurve(0.33, 1, 0.68, 1, duration: 1.6)) { drawn = 1 }
            try? await Task.sleep(for: .seconds(1.36))
            withAnimation(.easeOut(duration: 0.5)) { ends = true }
        }
    }
}

/// 5. The widget, on a real-looking phone held straight on, fading out at the bottom of the picture.
private struct AddWidget: View {
    var body: some View {
        StepLayout(design: CGSize(width: 320, height: 430)) {
            AngledPhone()
                .frame(width: 300, height: 613, alignment: .top)
                .frame(width: 320, height: 430, alignment: .top)
                .clipped()
                .mask(LinearGradient(
                    stops: [.init(color: .black, location: 0.72), .init(color: .clear, location: 1)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .growIn(0.2, duration: 1.2, from: 0.97, rise: 24)
        } words: {
            StepHeadline(text: "Keep your whim on your Home Screen.")
        }
    }
}
