import SwiftUI

struct PassWhimView: View {
    let currentWhim: Whim
    let date: Date
    var onSelect: (Whim) -> Void
    var onBack: () -> Void

    @State private var focusedWhimID: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var alternatives: [Whim] {
        let trio = WhimProvider.whimsForDate(date)
        let pool = [trio.default] + trio.alternatives
        var seen = Set<String>()
        return pool
            .filter { $0.id != currentWhim.id }
            .filter { seen.insert($0.id).inserted }
            .prefix(2)
            .map { $0 }
    }

    private var focusedWhim: Whim? {
        guard let focusedWhimID else { return nil }
        return alternatives.first(where: { $0.id == focusedWhimID })
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.whimBlueBg.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    header
                        .padding(.top, 8)
                    alternativesStage(in: geo)
                        .padding(.top, 22)
                    Spacer(minLength: 0)
                }

                if let focusedWhim {
                    focusedOverlay(whim: focusedWhim)
                        .transition(.opacity)
                        .zIndex(20)
                }
            }
            .animation(reduceMotion ? .none : .spring(response: 0.42, dampingFraction: 0.84), value: focusedWhimID)
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                onBack()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color.whimNearBlack)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Choose a new whim")
                .font(.instrumentSerifItalic(34))
                .foregroundStyle(Color.whimNearBlack)

            Text("Pick one of today’s other options.")
                .font(.instrumentSerif(18))
                .foregroundStyle(Color.whimNearBlack.opacity(0.65))
        }
        .padding(.horizontal, 24)
    }

    private func alternativesStage(in geo: GeometryProxy) -> some View {
        ZStack {
            ForEach(Array(alternatives.enumerated()), id: \.element.id) { index, whim in
                let isFocused = focusedWhimID == whim.id
                AlternativeWhimCard(whim: whim)
                    .scaleEffect(isFocused ? 1.03 : 1)
                    .rotationEffect(.degrees(isFocused ? 0 : cardAngle(for: index)))
                    .offset(x: isFocused ? 0 : cardOffset(for: index, width: geo.size.width).x,
                            y: isFocused ? -8 : cardOffset(for: index, width: geo.size.width).y)
                    .shadow(color: .black.opacity(isFocused ? 0.22 : 0.14), radius: isFocused ? 18 : 12, y: isFocused ? 8 : 4)
                    .zIndex(isFocused ? 10 : Double(index))
                    .onTapGesture {
                        Haptics.impact(.light)
                        focusedWhimID = whim.id
                    }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel("Whim option: \(whim.text)")
                    .accessibilityHint("Shows this option in focus")
            }
        }
        .frame(maxWidth: .infinity, minHeight: 380, maxHeight: 420, alignment: .top)
    }

    private func focusedOverlay(whim: Whim) -> some View {
        ZStack {
            Color.black.opacity(0.42)
                .ignoresSafeArea()
                .onTapGesture {
                    focusedWhimID = nil
                }

            VStack(spacing: 16) {
                AlternativeWhimCard(whim: whim, isFocused: true)

                WhimButton(title: "Confirm new whim", style: .primary) {
                    Haptics.impact(.medium)
                    onSelect(whim)
                }
                .padding(.horizontal, 28)

                Button {
                    focusedWhimID = nil
                } label: {
                    Text("Back")
                        .font(.instrumentSansMedium(16))
                        .foregroundStyle(Color.white.opacity(0.92))
                        .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 24)
        }
    }

    private func cardAngle(for index: Int) -> Double {
        index == 0 ? -5.5 : 6
    }

    private func cardOffset(for index: Int, width: CGFloat) -> (x: CGFloat, y: CGFloat) {
        let horizontal = min(56, width * 0.14)
        if index == 0 {
            return (-horizontal, 8)
        }
        return (horizontal, 132)
    }
}

private struct AlternativeWhimCard: View {
    let whim: Whim
    var isFocused: Bool = false

    var body: some View {
        VStack(spacing: -6) {
            WhimPaperCard(text: whim.text, fontSize: isFocused ? 30 : 24)
                .fixedSize(horizontal: false, vertical: true)

            ZStack {
                Image(whim.illustration)
                    .resizable()
                    .scaledToFit()
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
            }
            .frame(width: isFocused ? 290 : 250, height: isFocused ? 220 : 185)
        }
        .frame(width: isFocused ? 300 : 260)
    }
}

#Preview {
    PassWhimView(
        currentWhim: WhimProvider.whimsForDate().default,
        date: .now,
        onSelect: { _ in },
        onBack: {}
    )
}
