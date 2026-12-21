import SwiftUI

/// Pops content into view with a short, capped stagger: from 90% scale (never zero), slightly low,
/// soft and clear, on a light spring. Decorative only: it never blocks a tap. Reduce Motion fades.
struct PopIn: ViewModifier {
    let index: Int
    var from: CGFloat = 0.9
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 35ms between items, and the whole cascade starts within 0.4s however many items there are.
    static func delay(for index: Int) -> Double {
        min(Double(index) * 0.035, 0.4)
    }

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .scaleEffect(shown || reduceMotion ? 1 : from)
            .offset(y: shown || reduceMotion ? 0 : 8)
            .blur(radius: shown || reduceMotion ? 0 : 4)
            .onAppear {
                let animation: Animation = reduceMotion
                    ? .easeOut(duration: 0.2)
                    : .spring(duration: 0.5, bounce: 0.28).delay(Self.delay(for: index))
                withAnimation(animation) { shown = true }
            }
    }
}

extension View {
    func popIn(_ index: Int, from scale: CGFloat = 0.9) -> some View {
        modifier(PopIn(index: index, from: scale))
    }
}
