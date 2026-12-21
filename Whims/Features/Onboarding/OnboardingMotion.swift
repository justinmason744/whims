import SwiftUI
import WhimsUI

/// A step's visual, drawn at its design height and scaled down when needed, so it always ends
/// a clear gap above the headline. Nothing in a visual may overlap text.
struct VisualBox: ViewModifier {
    let design: CGFloat
    let screen: CGFloat

    func body(content: Content) -> some View {
        let bottom = screen * 0.6 - 44
        let scale = min(1, max(0.5, (bottom - 24) / design))
        content
            .frame(height: design)
            .scaleEffect(scale, anchor: .bottom)
            .frame(height: design * scale)
            .padding(.top, bottom - design * scale)
    }
}

extension View {
    func visualBox(_ design: CGFloat, screen: CGFloat) -> some View {
        modifier(VisualBox(design: design, screen: screen))
    }
}

/// A one-time pop-in with a soft overshoot, delayed to its turn.
struct GrowIn: ViewModifier {
    let delay: Double
    let duration: Double
    var from: CGFloat = 0.2
    var rise: CGFloat = 0
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .scaleEffect(shown || reduceMotion ? 1 : from)
            .offset(y: shown || reduceMotion ? 0 : rise)
            .onAppear {
                withAnimation(.spring(duration: duration, bounce: 0.35).delay(reduceMotion ? 0 : delay)) { shown = true }
            }
    }
}

extension View {
    func growIn(_ delay: Double, duration: Double = 0.9, from: CGFloat = 0.2, rise: CGFloat = 0) -> some View {
        modifier(GrowIn(delay: delay, duration: duration, from: from, rise: rise))
    }
}

// MARK: Steps

// 1. "A whim is a small ___ that makes someone's day, including yours." The word and its character
