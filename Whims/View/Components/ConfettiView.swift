import SwiftUI

// MARK: - Confetti Data

struct ConfettiPiece: Identifiable {
    let id: Int
    let normalizedX: CGFloat
    let size: CGFloat
    let aspectRatio: CGFloat
    let color: Color
    let targetRotation: Double
    let duration: Double
    let drift: CGFloat
    let startDelay: Double
}

// MARK: - Confetti Layer

struct ConfettiLayer: View {
    let pieces: [ConfettiPiece]
    let started: Bool
    let screenSize: CGSize

    var body: some View {
        ZStack {
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: 3)
                    .fill(piece.color)
                    .frame(width: piece.size, height: piece.size * piece.aspectRatio)
                    .rotationEffect(.degrees(started ? piece.targetRotation : 0))
                    .position(
                        x: piece.normalizedX * screenSize.width + (started ? piece.drift : 0),
                        y: started ? screenSize.height + 50 : -50
                    )
                    .animation(
                        .easeIn(duration: piece.duration).delay(piece.startDelay),
                        value: started
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Factory

extension ConfettiPiece {
    private static let colors: [Color] = [
        .whimGreen,
        Color.whimPaper,
        Color(red: 0.78, green: 0.92, blue: 0.97)
    ]

    static func generate(count: Int = 20) -> [ConfettiPiece] {
        (0..<count).map { i in
            ConfettiPiece(
                id: i,
                normalizedX: CGFloat.random(in: 0.05...0.95),
                size: CGFloat.random(in: 20...40),
                aspectRatio: CGFloat.random(in: 0.6...1.0),
                color: colors[Int.random(in: 0..<3)],
                targetRotation: Double.random(in: -180...180),
                duration: Double.random(in: 0.8...1.4),
                drift: CGFloat.random(in: -30...30),
                startDelay: Double.random(in: 0...0.3)
            )
        }
    }
}
