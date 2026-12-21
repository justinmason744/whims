import SwiftUI

/// A soft swap: the old one blurs and fades as it sinks a touch, the new one sharpens into place.
/// Smooth at any frame rate, and nothing jumps.
struct BlurFadeModifier: ViewModifier {
    let amount: Double

    func body(content: Content) -> some View {
        content
            .blur(radius: 10 * amount)
            .opacity(1 - amount)
            .scaleEffect(1 - 0.04 * amount)
    }
}

extension AnyTransition {
    static var blurFade: AnyTransition {
        .asymmetric(
            insertion: .modifier(active: BlurFadeModifier(amount: 1), identity: BlurFadeModifier(amount: 0))
                .combined(with: .offset(y: 6)),
            removal: .modifier(active: BlurFadeModifier(amount: 1), identity: BlurFadeModifier(amount: 0))
                .combined(with: .offset(y: -6))
        )
    }
}
