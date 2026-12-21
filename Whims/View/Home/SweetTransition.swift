import SwiftUI

struct SweetTransition: View {
    enum Mode {
        case join
        case completion
    }

    let whim: Whim
    let mode: Mode
    var showsSavedBadge: Bool = false
    var autoCompleteAfter: TimeInterval? = nil
    var onComplete: () -> Void = {}

    @State private var showHero = false
    @State private var showCopy = false
    @State private var showCard = false
    @State private var showButton = false
    @State private var showSavedBadge = false
    @State private var didComplete = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                Spacer(minLength: max(geo.safeAreaInsets.top, 16))

                VStack(spacing: 18) {
                    hero
                        .opacity(showHero ? 1 : 0)
                        .scaleEffect(showHero ? 1 : 0.94)
                        .offset(y: showHero ? 0 : 16)

                    VStack(spacing: 10) {
                        Text("Sweet.")
                            .font(.instrumentSerifItalic(56))
                            .foregroundStyle(mode == .join ? Color.white : Color.whimNearBlack)

                        Text(supportingCopy)
                            .instrumentSansFont(15)
                            .foregroundStyle(copyColor)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    .opacity(showCopy ? 1 : 0)
                    .offset(y: showCopy ? 0 : 10)

                    panelWithBadge
                        .opacity(showCard ? 1 : 0)
                        .scaleEffect(showCard ? 1 : 0.98)
                        .offset(y: showCard ? 0 : 10)
                }
                .padding(.horizontal, 24)

                Spacer(minLength: 20)

                if mode == .join {
                    WhimButton(title: "Continue") {
                        completeFlow()
                    }
                    .accessibilityHint("Returns to your active whim")
                    .opacity(showButton ? 1 : 0)
                    .padding(.horizontal, 24)
                    .padding(.bottom, max(geo.safeAreaInsets.bottom, 24))
                } else {
                    Text("Opening your log…")
                        .instrumentSansMediumFont(15)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.58))
                        .opacity(showButton ? 1 : 0)
                        .padding(.bottom, max(geo.safeAreaInsets.bottom, 28))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(backgroundColor.ignoresSafeArea())
        }
        .onAppear {
            Haptics.success()
            if reduceMotion {
                showHero = true
                showCopy = true
                showCard = true
                showSavedBadge = mode == .completion && showsSavedBadge
                showButton = true
            } else {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.84)) {
                    showHero = true
                }
                withAnimation(.easeOut(duration: 0.25).delay(0.08)) {
                    showCopy = true
                }
                withAnimation(.spring(response: 0.42, dampingFraction: 0.88).delay(0.14)) {
                    showCard = true
                }
                if mode == .completion && showsSavedBadge {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.8).delay(0.22)) {
                        showSavedBadge = true
                    }
                }
                withAnimation(.easeOut(duration: 0.2).delay(0.2)) {
                    showButton = true
                }
            }

            if let autoCompleteAfter {
                Task {
                    try? await Task.sleep(nanoseconds: UInt64(autoCompleteAfter * 1_000_000_000))
                    await MainActor.run {
                        completeFlow()
                    }
                }
            }
        }
    }

    private var hero: some View {
        Group {
            if mode == .join {
                Image(whim.illustration)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 220)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(Color.whimPaper)
                        .frame(height: 220)
                        .shadow(color: .black.opacity(0.08), radius: 10, y: 3)

                    Image(whim.illustration)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 170)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color.whimNearBlack.opacity(0.08), lineWidth: 1)
                )
            }
        }
    }

    private var joinedPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today’s whim")
                .instrumentSansMediumFont(11)
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(Color.whimNearBlack.opacity(0.55))

            Text(whim.text)
                .font(.instrumentSerif(22))
                .foregroundStyle(Color.whimNearBlack)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.whimNearBlack.opacity(0.08), lineWidth: 1)
        )
    }

    private var completedPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Completed")
                .instrumentSansMediumFont(11)
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(Color.whimNearBlack.opacity(0.5))

            Text(whim.text)
                .font(.instrumentSerif(24))
                .foregroundStyle(Color.whimNearBlack)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.whimNearBlack.opacity(0.08), lineWidth: 1)
        )
    }

    private var supportingCopy: String {
        switch mode {
        case .join:
            return "You joined today’s whim. Come back when you’ve done it, then reflect on how it went."
        case .completion:
            return "Your reflection is saved. Today’s whim is now logged in your past whims."
        }
    }

    private var backgroundColor: Color {
        mode == .join ? Color.whimGreen : Color.whimPaper
    }

    private var copyColor: Color {
        mode == .join ? Color.white.opacity(0.9) : Color.whimNearBlack.opacity(0.62)
    }

    private func completeFlow() {
        guard !didComplete else { return }
        didComplete = true
        onComplete()
    }

    @ViewBuilder
    private var panel: some View {
        if mode == .join {
            joinedPanel
        } else {
            completedPanel
        }
    }

    private var panelWithBadge: some View {
        panel
            .overlay(alignment: .topTrailing) {
                if mode == .completion && showsSavedBadge {
                    savedBadge
                        .opacity(showSavedBadge ? 1 : 0)
                        .scaleEffect(showSavedBadge ? 1 : 0.8)
                }
            }
    }

    private var savedBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14))
            Text("Saved")
                .instrumentSansMediumFont(12)
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, 10)
        .frame(height: 28)
        .background(Capsule().fill(Color.whimGreen))
        .padding(10)
    }
}
