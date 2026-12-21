import SwiftUI
import WhimsCore

/// A whim's character, drawn live: wobbly hand-inked lines over real watercolor.
///
/// The line boils (Squigglevision): three redraws a second from three seeds, so it feels
/// hand-drawn and alive without being busy. With `reveal`, the character comes to life when it
/// appears: paint, then the outline draws itself, then the face, then arms. Reduce Motion
/// stops the boil and shows the character at once.
public struct CharacterView: View {
    public enum Mood: String, Sendable {
        case waiting, holding, done

        var character: CharacterMood {
            switch self {
            case .waiting: .waiting
            case .holding: .holding
            case .done: .done
            }
        }
    }

    let spec: CharacterSpec
    let boils: Bool
    let reveal: Bool
    let revealDelay: Double
    let style: InkStyle

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealStart: Date?
    @State private var revealing = false

    /// How long coming to life takes. Slow on purpose: it is the moment people watch.
    public static let revealDuration: Double = 1.6

    /// - Parameters:
    ///   - feeling: Shows the feeling's face and paint instead of the kind's own.
    ///   - grey: A faded version, for "before" states in onboarding.
    ///   - painted: Off draws the line only, for characters standing in their own pool of paint.
    ///   - reveal: Plays come-to-life when the view appears (and when its identity changes).
    public init(
        kind: Kind,
        mood: Mood = .waiting,
        feeling: FeelingPreset? = nil,
        boils: Bool = true,
        grey: Bool = false,
        painted: Bool = true,
        reveal: Bool = false,
        revealDelay: Double = 0
    ) {
        var spec = CharacterSpec(
            body: BodyShape(kind),
            face: feeling.map { .expression(Expression($0)) } ?? .own,
            mood: mood.character,
            paint: feeling.map { Palette.ramp(for: $0) } ?? Palette.ramp(for: kind),
            paintAngle: feeling.map(\.paintAngle) ?? kind.paintAngle
        )
        if grey {
            spec.paint = Palette.greyPaint
            spec.line = Palette.greyLine
        }
        if !painted { spec.paint = nil }
        self.init(spec: spec, boils: boils, reveal: reveal, revealDelay: revealDelay)
    }

    public init(spec: CharacterSpec, boils: Bool = true, reveal: Bool = false, revealDelay: Double = 0, style: InkStyle = .standard) {
        self.spec = spec
        self.boils = boils
        self.reveal = reveal
        self.revealDelay = revealDelay
        self.style = style
    }

    public var body: some View {
        let animating = reveal && !reduceMotion
        TimelineView(.animation(
            minimumInterval: isRevealing ? nil : 1.0 / 3,
            paused: reduceMotion || (!boils && !isRevealing)
        )) { timeline in
            Canvas { context, size in
                let now = timeline.date
                let drawing = animating && progress(at: now) < 1
                // While it draws in, the line holds still so the stroke glides at full frame rate;
                // the low-fps boil starts once it is drawn.
                let time = drawing ? (revealStart ?? now).timeIntervalSinceReferenceDate : now.timeIntervalSinceReferenceDate
                let side = min(size.width, size.height)
                CharacterRenderer.draw(
                    spec,
                    in: context,
                    center: CGPoint(x: size.width / 2, y: size.height / 2),
                    size: side * 0.62,
                    time: (time * 3).rounded(.down) / 3,
                    boil: boils && !reduceMotion && !drawing ? Int(time * 3) % 3 : 0,
                    reveal: animating ? progress(at: now) : 1,
                    style: style,
                    moving: boils && !reduceMotion && !drawing
                )
            }
        }
        .accessibilityHidden(true)
        .onAppear {
            if animating { start(after: revealDelay) }
        }
        .onChange(of: spec) {
            if animating { start(after: 0) }
        }
        // Turning `reveal` on later (say, when scrolled into view) plays it then.
        .onChange(of: reveal) { _, isOn in
            if isOn, !reduceMotion { start(after: revealDelay) }
        }
        .task(id: revealStart) {
            guard let revealStart else { return }
            try? await Task.sleep(for: .seconds(max(0, revealStart.timeIntervalSinceNow) + Self.revealDuration))
            revealing = false
        }
    }

    private func start(after delay: Double) {
        revealStart = Date.now.addingTimeInterval(delay)
        revealing = true
    }

    private var isRevealing: Bool {
        reveal && !reduceMotion && (revealing || revealStart == nil)
    }

    private func progress(at date: Date) -> Double {
        guard let revealStart else { return 0 }
        return min(1, max(0, date.timeIntervalSince(revealStart) / Self.revealDuration))
    }
}

extension Kind {
    /// The angle the paint is laid at, from the board palette.
    var paintAngle: CGFloat {
        switch self {
        case .reachOut: 0.6
        case .sayIt: 1.5
        case .stranger: -1.1
        case .share: 0.3
        case .wander: 2.0
        }
    }
}

extension FeelingPreset {
    var paintAngle: CGFloat {
        switch self {
        case .brave: 0.8
        case .giddy: -1.6
        case .lucky: 1.9
        case .proud: 2.4
        case .awkward: -0.4
        case .relieved: 0.5
        }
    }
}

#Preview {
    VStack {
        HStack {
            ForEach(Kind.allCases, id: \.self) { kind in
                CharacterView(kind: kind, reveal: true).frame(width: 80, height: 80)
            }
        }
        HStack {
            ForEach(Kind.allCases, id: \.self) { kind in
                CharacterView(kind: kind, mood: .done).frame(width: 80, height: 80)
            }
        }
    }
    .background(Ground())
}
