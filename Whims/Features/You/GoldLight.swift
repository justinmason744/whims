import SwiftUI

/// Light on polished gold: a warm gold that runs to near white where it catches the light, with
/// the highlight slowly sweeping across. Use it as a fill and mask it with a shape.
struct GoldLight: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let stops: [Gradient.Stop] = [
        .init(color: Color(red: 0.8, green: 0.6, blue: 0.24), location: 0),
        .init(color: Color(red: 0.95, green: 0.83, blue: 0.53), location: 0.28),
        .init(color: Color(red: 1, green: 0.98, blue: 0.93), location: 0.44),
        .init(color: .white, location: 0.5),
        .init(color: Color(red: 0.97, green: 0.87, blue: 0.6), location: 0.62),
        .init(color: Color(red: 0.84, green: 0.65, blue: 0.29), location: 1)
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { timeline in
            let phase = reduceMotion ? 0.5 : (timeline.date.timeIntervalSinceReferenceDate / 3.2).truncatingRemainder(dividingBy: 1)
            let shift = CGFloat(phase) * 2 - 0.5
            LinearGradient(
                stops: Self.stops,
                startPoint: UnitPoint(x: shift - 0.8, y: shift - 0.9),
                endPoint: UnitPoint(x: shift + 0.4, y: shift + 0.3)
            )
        }
        .accessibilityHidden(true)
    }
}

/// A four-point sparkle that twinkles: grows, glints and fades on its own rhythm.
struct Sparkle: View {
    let size: CGFloat
    let phase: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let wave = reduceMotion ? 0.8 : max(0, sin((time / 1.9 + phase) * .pi * 2))
            SparkleShape()
                .fill(LinearGradient(stops: GoldLight.stops, startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size, height: size)
                .scaleEffect(0.35 + 0.65 * wave)
                .rotationEffect(.degrees(wave * 20))
                .opacity(wave)
                .shadow(color: Color(red: 1, green: 0.85, blue: 0.45).opacity(0.6 * wave), radius: 3)
        }
        .accessibilityHidden(true)
    }
}

struct SparkleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let waist = radius * 0.2
        var path = Path()
        for index in 0 ..< 4 {
            let angle = CGFloat(index) * .pi / 2 - .pi / 2
            let tip = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            let next = angle + .pi / 2
            let nextTip = CGPoint(x: center.x + cos(next) * radius, y: center.y + sin(next) * radius)
            let control = CGPoint(x: center.x + cos(angle + .pi / 4) * waist, y: center.y + sin(angle + .pi / 4) * waist)
            if index == 0 { path.move(to: tip) }
            path.addQuadCurve(to: nextTip, control: control)
        }
        path.closeSubpath()
        return path
    }
}
