import SwiftUI
import WhimsCore
import WhimsUI

/// From onboarding into the first whim: the date, the character comes to life, the whim rises
/// under it with room to breathe, the hold pebble draws in, then it settles into Today.
struct FirstWhimSplash: View {
    @Environment(AppModel.self) private var app
    @State private var phase = 0

    var body: some View {
        let today = WhimDay(now: .now)
        let whim = Schedule.bundled.dailyWhims(for: today).main
        ZStack {
            Ground()
            VStack(spacing: 0) {
                Text(today.longTitle)
                    .whimsType(.bodyMedium)
                    .foregroundStyle(Palette.inkSecondary)
                    .opacity(phase >= 1 ? 1 : 0)
                    .padding(.bottom, 20)
                // Bigger, and drawn in place: no fade fighting the line as it draws.
                ZStack {
                    if phase >= 2 { CharacterView(kind: whim.kind, reveal: true) }
                }
                .frame(width: 260, height: 220)
                Text(whim.text)
                    .whimsType(.whim)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
                    .padding(.top, 32)
                    .opacity(phase >= 3 ? 1 : 0)
                    .offset(y: phase >= 3 ? 0 : 16)
                Spacer()
                HoldToConfirm(progress: .constant(0)) {}
                    .allowsHitTesting(false)
                    .opacity(phase >= 4 ? 1 : 0)
                    .scaleEffect(phase >= 4 ? 1 : 0.92)
                    .padding(.bottom, 120)
            }
            .padding(.top, 150)
            .foregroundStyle(Palette.ink)
        }
        .task {
            for (next, wait) in [(1, 0.3), (2, 0.6), (3, 1.4), (4, 0.8)] {
                try? await Task.sleep(for: .seconds(wait))
                withAnimation(.easeOut(duration: 0.7)) { phase = next }
            }
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.easeInOut(duration: 0.6)) { app.enterApp() }
        }
    }
}
