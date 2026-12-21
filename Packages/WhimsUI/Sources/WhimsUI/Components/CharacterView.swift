import SwiftUI
import WhimsCore

/// A whim's character: one per kind, with its own face, painted in watercolor.
///
/// The line boils (Squigglevision): every few frames the drawing shifts by a hair, so it feels
/// hand-drawn and alive. Boil stops with Reduce Motion.
public struct CharacterView: View {
    public enum Mood: String, Sendable {
        case waiting, holding, done
    }

    let kind: Kind
    let mood: Mood
    let feeling: FeelingPreset?
    let boils: Bool
    let grey: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - feeling: Shows the feeling's face instead of the kind's own (used on notes and the picker).
    ///   - grey: A faded, unpainted version, for "before" states in onboarding.
    public init(kind: Kind, mood: Mood = .waiting, feeling: FeelingPreset? = nil, boils: Bool = true, grey: Bool = false) {
        self.kind = kind
        self.mood = mood
        self.feeling = feeling
        self.boils = boils
        self.grey = grey
    }

    public var body: some View {
        let image = Image(assetName, bundle: .module)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .saturation(grey ? 0 : 1)
            .opacity(grey ? 0.45 : 1)
            .accessibilityHidden(true)

        if boils, !reduceMotion {
            TimelineView(.periodic(from: .now, by: 1.0 / 8)) { context in
                let frame = Int(context.date.timeIntervalSinceReferenceDate * 8) % 3
                image.modifier(Boil(frame: frame))
            }
        } else {
            image
        }
    }

    var assetName: String {
        if let feeling { return "stranger-feeling-\(feeling.rawValue)" }
        return "\(kind.assetPrefix)-\(mood.rawValue)"
    }
}

/// Three slightly different "redraws" of the same drawing.
private struct Boil: ViewModifier {
    let frame: Int

    private struct Redraw {
        let shift: CGSize
        let angle: Double
        let stretch: CGFloat
    }

    private static let redraws = [
        Redraw(shift: .zero, angle: 0, stretch: 1),
        Redraw(shift: CGSize(width: 0.6, height: -0.4), angle: 0.7, stretch: 1.006),
        Redraw(shift: CGSize(width: -0.5, height: 0.5), angle: -0.6, stretch: 0.995)
    ]

    func body(content: Content) -> some View {
        let redraw = Self.redraws[frame]
        content
            .scaleEffect(x: redraw.stretch, y: 2 - redraw.stretch)
            .rotationEffect(.degrees(redraw.angle))
            .offset(redraw.shift)
    }
}

extension Kind {
    var assetPrefix: String {
        switch self {
        case .reachOut: "reach"
        case .sayIt: "say"
        case .stranger: "stranger"
        case .share: "share"
        case .wander: "wander"
        }
    }
}

#Preview {
    HStack {
        ForEach(Kind.allCases, id: \.self) { kind in
            CharacterView(kind: kind).frame(width: 64, height: 64)
        }
    }
}
