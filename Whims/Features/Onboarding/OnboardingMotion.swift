import SwiftUI
import WhimsUI

/// Every onboarding step has the same frame: the picture centered in the open space, and the text
/// set low, bottom-aligned just above the button. Pictures are drawn at a design size and scale down
/// to fit, so nothing ever overlaps the text.
struct StepLayout<Visual: View, Words: View>: View {
    let design: CGSize
    @ViewBuilder var visual: Visual
    @ViewBuilder var words: Words

    /// Space for the progress bar and Skip.
    static var headerSpace: CGFloat { 96 }
    /// From the bottom of the screen to the bottom of the text: the button and a clear gap.
    static var buttonSpace: CGFloat { 132 }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: Self.headerSpace)
            GeometryReader { box in
                let scale = min(1, box.size.width / design.width, box.size.height / design.height)
                visual
                    .frame(width: design.width, height: design.height)
                    .scaleEffect(scale)
                    .frame(width: box.size.width, height: box.size.height)
            }
            words
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 32)
                .padding(.top, 20)
                .padding(.bottom, Self.buttonSpace)
        }
        .foregroundStyle(Palette.ink)
    }
}

/// An onboarding headline: the one size every step's words use.
struct StepHeadline: View {
    let text: String

    var body: some View {
        Text(text).whimsType(.whim)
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
                withAnimation(.spring(duration: duration, bounce: 0.12).delay(reduceMotion ? 0 : delay)) { shown = true }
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

/// Something rising gently into place: a short lift and a fade on a smooth curve, no bounce.
struct Rise: ViewModifier {
    let delay: Double
    let distance: CGFloat
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : distance)
            .onAppear {
                withAnimation(.smooth(duration: 0.9).delay(reduceMotion ? 0 : delay)) { shown = true }
            }
    }
}

extension View {
    func rise(_ delay: Double, distance: CGFloat = 16) -> some View {
        modifier(Rise(delay: delay, distance: distance))
    }
}
