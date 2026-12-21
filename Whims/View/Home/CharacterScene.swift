import SwiftUI

struct CharacterScene: View {
    let illustrationName: String

    var body: some View {
        ZStack(alignment: .bottom) {
            HillScene()

            CharacterIllustration(illustrationName: illustrationName)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: Alignment.bottom)
                .offset(y: -62)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: Alignment.bottom)
        .clipped()
    }
}

struct HillScene: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            HillShape()
                .fill(Color.whimGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 340)
                .overlay(
                    HillCurveStroke()
                        .stroke(Color.whimNearBlack, lineWidth: 6)
                        .frame(maxWidth: .infinity)
                        .frame(height: 340)
                )

            HillDecorations()
                .frame(maxWidth: .infinity)
                .frame(height: 340)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: Alignment.bottom)
        .clipped()
    }
}

struct CharacterIllustration: View {
    let illustrationName: String
    @State private var isFloating = false

    var body: some View {
        Image(illustrationName)
            .resizable()
            .scaledToFit()
            .frame(height: 320)
            .offset(y: isFloating ? -8 : -2)
            .animation(
                .easeInOut(duration: 2.5).repeatForever(autoreverses: true),
                value: isFloating
            )
            .onAppear {
                isFloating = true
            }
    }
}

struct HillDecorations: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ForEach(decorationPositions, id: \.0) { item in
                Image(systemName: "sparkle")
                    .font(.system(size: item.3))
                    .foregroundStyle(.white.opacity(item.4))
                    .position(
                        x: w * item.1,
                        y: h * item.2
                    )
            }
        }
        .allowsHitTesting(false)
    }

    private var decorationPositions: [(Int, CGFloat, CGFloat, CGFloat, Double)] {
        [
            (0, 0.12, 0.55, 8, 0.4),
            (1, 0.28, 0.42, 6, 0.3),
            (2, 0.45, 0.62, 7, 0.35),
            (3, 0.65, 0.38, 5, 0.25),
            (4, 0.78, 0.52, 8, 0.4),
            (5, 0.88, 0.45, 6, 0.3),
            (6, 0.35, 0.72, 5, 0.2),
            (7, 0.55, 0.48, 7, 0.35),
            (8, 0.20, 0.68, 6, 0.25),
            (9, 0.72, 0.65, 5, 0.3),
        ]
    }
}
