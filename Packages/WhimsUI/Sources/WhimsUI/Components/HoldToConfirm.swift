import SwiftUI

/// A hand-drawn pebble outline: wider than tall, slightly lumpy.
public struct PebbleShape: Shape {
    var seed: Int

    public init(seed: Int = 0) { self.seed = seed }

    public func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let rx = rect.width / 2
        let ry = rect.height / 2
        let steps = 64
        let phase = Double(seed % 3) * 0.7
        var path = Path()
        for index in 0 ... steps {
            let angle = Double(index) / Double(steps) * 2 * .pi
            // A squircle-ish pebble with a soft lump on top and a flatter bottom.
            let cosine = cos(angle)
            let sine = sin(angle)
            let exponent = 0.62
            var x = CGFloat(copysign(pow(abs(cosine), exponent), cosine)) * rx
            var y = CGFloat(copysign(pow(abs(sine), exponent), sine)) * ry
            let lump = 1 + 0.035 * sin(angle * 2 + phase) + 0.02 * sin(angle * 5 + phase * 2)
            x *= lump
            y *= lump * (sine > 0 ? 0.96 : 1.02)
            let point = CGPoint(x: center.x + x, y: center.y + y)
            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

/// "I did it": hold to finish. Paint rises inside the pebble while held; letting go early drains it.
/// Finishing needs the full hold, the same with Reduce Motion, so it can't be done by accident.
public struct HoldToConfirm: View {
    let title: String
    @Binding var progress: Double
    let onComplete: () -> Void

    @State private var pressing = false
    @State private var holdTask: Task<Void, Never>?
    @State private var boilSeed = 0
    @State private var completions = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ title: String = "I did it", progress: Binding<Double>, onComplete: @escaping () -> Void) {
        self.title = title
        _progress = progress
        self.onComplete = onComplete
    }

    public var body: some View {
        let ramp = Palette.hold
        ZStack {
            PebbleShape(seed: boilSeed).fill(.white.opacity(0.92))
            GeometryReader { proxy in
                LinearGradient(colors: [ramp.strong, ramp.mid, ramp.soft], startPoint: .bottom, endPoint: .top)
                    .frame(height: proxy.size.height * progress)
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .mask(PebbleShape(seed: boilSeed))
            PebbleShape(seed: boilSeed)
                .stroke(Palette.ink, style: StrokeStyle(lineWidth: 3.2, lineCap: .round, lineJoin: .round))
            Text(title)
                .whimsType(.bodyLarge)
                .fontWeight(.medium)
                .foregroundStyle(Palette.ink)
        }
        .frame(width: 184, height: 68)
        .scaleEffect(pressing && !reduceMotion ? 0.97 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: pressing)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in if !pressing { begin() } }
                .onEnded { _ in cancel() }
        )
        .sensoryFeedback(.impact(weight: .light), trigger: pressing) { _, new in new }
        .sensoryFeedback(.success, trigger: completions)
        .task(id: pressing) {
            // The line boils faster while held.
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(pressing ? 90 : 160))
                boilSeed = (boilSeed + 1) % 3
            }
        }
        .accessibilityElement()
        .accessibilityLabel(title)
        .accessibilityHint("Touch and hold to finish today's whim")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { finish() }
    }

    private func begin() {
        pressing = true
        withAnimation(Motion.holdFill.standard) { progress = 1 }
        holdTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(Motion.holdFill.duration))
            guard !Task.isCancelled, pressing else { return }
            finish()
        }
    }

    private func cancel() {
        guard pressing else { return }
        pressing = false
        holdTask?.cancel()
        // The fill's model value is already 1 while it animates up, so always drain on an early release.
        withAnimation(.easeOut(duration: 0.35)) { progress = 0 }
    }

    private func finish() {
        pressing = false
        completions += 1
        onComplete()
    }
}

#Preview {
    @Previewable @State var progress = 0.0
    ZStack {
        Ground(holdGlow: progress)
        HoldToConfirm(progress: $progress) {}
    }
}
