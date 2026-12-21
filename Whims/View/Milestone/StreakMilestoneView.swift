import SwiftUI

struct StreakMilestoneView: View {
    let milestone: Int
    var onDismiss: () -> Void

    @State private var showCharacter = false
    @State private var showNumber = false
    @State private var showSubtitle = false
    @State private var showContext = false
    @State private var showButton = false
    @State private var showConfetti = false
    @State private var confettiPieces: [ConfettiPiece] = ConfettiPiece.generate(count: 24)

    private var illustrationName: String {
        switch milestone {
        case 7: return "walk"
        case 30: return "sitting"
        default: return "wave"
        }

// MARK: - Preview

#Preview("30-day") {
    StreakMilestoneView(milestone: 30, onDismiss: { })
}
    }

    private var contextLine: String {
        switch milestone {
        case 7: return "One full week of whims."
        case 30: return "Thirty days. A habit."
        default: return "One hundred. You're different now."
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.whimBlueBg.ignoresSafeArea()

                ConfettiLayer(
                    pieces: confettiPieces,
                    started: showConfetti,
                    screenSize: geo.size
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()

                    // Character
                    Image(illustrationName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 240)
                        .scaleEffect(showCharacter ? 1.0 : 0.3)
                        .opacity(showCharacter ? 1 : 0)

                    Spacer().frame(height: 40)

                    // Streak number
                    Text("\(milestone)")
                        .font(.instrumentSerif(120))
                        .foregroundStyle(Color.whimNearBlack)
                        .scaleEffect(showNumber ? 1.0 : 0.5)
                        .opacity(showNumber ? 1 : 0)

                    // "day streak"
                    Text("day streak")
                        .font(.instrumentSerifItalic(24))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.6))
                        .opacity(showSubtitle ? 1 : 0)
                        .offset(y: showSubtitle ? 0 : 10)

                    Spacer().frame(height: 32)

                    // Context line
                    Text(contextLine)
                        .instrumentSansFont(16)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.55))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .opacity(showContext ? 1 : 0)

                    Spacer()

                    // Continue button
                    Button {
                        Haptics.impact(.medium)
                        onDismiss()
                    } label: {
                        Text("Continue")
                            .instrumentSansMediumFont(17)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Capsule().fill(Color.whimNearBlack))
                    }
                    .padding(.horizontal, 48)
                    .opacity(showButton ? 1 : 0)
                    .offset(y: showButton ? 0 : 10)
                    .padding(.bottom, 60)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            Haptics.success()

            // Phase 1: Character (0.1s delay)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                showCharacter = true
            }

            // Confetti (0.2s)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                showConfetti = true
            }

            // Phase 2: Streak number (0.3s delay)
            withAnimation(.spring(response: 0.55, dampingFraction: 0.65).delay(0.3)) {
                showNumber = true
            }

            // Phase 3: "day streak" (0.5s delay)
            withAnimation(.easeOut(duration: 0.4).delay(0.5)) {
                showSubtitle = true
            }

            // Phase 4: Context line (0.7s delay)
            withAnimation(.easeOut(duration: 0.4).delay(0.7)) {
                showContext = true
            }

            // Phase 5: Continue button (0.9s delay)
            withAnimation(.easeOut(duration: 0.4).delay(0.9)) {
                showButton = true
            }
        }
    }
}

#Preview {
    StreakMilestoneView(milestone: 30, onDismiss: { })
}
