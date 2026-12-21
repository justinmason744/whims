import SwiftUI

struct WhyThisWorksView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var didAppear = false
    @State private var pulse = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 10) {
                topBar
                introSection

                conceptCard(
                    index: 0,
                    title: "Small action",
                    body: "Small actions are easier to start, so they actually happen.",
                    graphic: { SmallActionGraphic(pulse: pulse) }
                )

                conceptCard(
                    index: 1,
                    title: "Outward attention",
                    body: "A small outward act can loosen internal mental loops.",
                    graphic: { OutwardAttentionGraphic(pulse: pulse) }
                )

                conceptCard(
                    index: 2,
                    title: "Reflection reinforces it",
                    body: "Reflecting helps the moment stick and feel meaningful.",
                    graphic: { ReflectionGraphic(pulse: pulse) }
                )

                conceptCard(
                    index: 3,
                    title: "Consistency matters",
                    body: "A gentle daily rhythm usually matters more than one big effort.",
                    graphic: { ConsistencyGraphic(pulse: pulse) }
                )

                Text("One small action. One honest reflection. One day at a time.")
                    .instrumentSansFont(14)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.74))
                    .padding(.horizontal, 4)
                    .padding(.top, 2)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whimBlueBg.ignoresSafeArea())
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if reduceMotion {
                didAppear = true
            } else {
                withAnimation(.easeOut(duration: 0.35)) {
                    didAppear = true
                }
                withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Color.whimNearBlack)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }

    private var introSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Why this works")
                .font(.instrumentSerifItalic(32))
                .foregroundStyle(Color.whimNearBlack)

            Text("Small actions plus brief reflection can gently improve mood and connection over time.")
                .instrumentSansFont(14)
                .foregroundStyle(Color.whimNearBlack.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 4)
    }

    private func conceptCard<Graphic: View>(
        index: Int,
        title: String,
        body: String,
        @ViewBuilder graphic: () -> Graphic
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            graphic()
                .frame(height: 44)

            Text(title)
                .font(.instrumentSerif(22))
                .foregroundStyle(Color.whimNearBlack)

            Text(body)
                .instrumentSansFont(13)
                .foregroundStyle(Color.whimNearBlack.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        )
        .opacity(didAppear ? 1 : 0)
        .offset(y: didAppear ? 0 : 10)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.3).delay(0.04 * Double(index)), value: didAppear)
    }
}

private struct SmallActionGraphic: View {
    let pulse: Bool

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.whimPaper)
                .frame(width: 54, height: 36)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.whimNearBlack.opacity(0.16), lineWidth: 1)
                )
                .overlay(
                    Text("tiny")
                        .instrumentSansFont(12)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.58))
                )

            Image(systemName: "arrow.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.whimNearBlack.opacity(0.5))
                .offset(x: pulse ? 2 : -1)

            RoundedRectangle(cornerRadius: 8)
                .fill(Color.whimGreen.opacity(0.16))
                .frame(width: 124, height: 36)
                .overlay(
                    Text("more likely done")
                        .instrumentSansFont(12)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.7))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.whimGreen.opacity(0.35), lineWidth: 1)
                )
        }
    }
}

private struct OutwardAttentionGraphic: View {
    let pulse: Bool

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(Color.whimNearBlack.opacity(0.12))
                .frame(width: 22, height: 22)

            Circle()
                .fill(Color.whimNearBlack.opacity(0.18))
                .frame(width: 28, height: 28)

            Capsule()
                .fill(Color.whimGreen.opacity(0.45))
                .frame(width: pulse ? 54 : 46, height: 6)

            Circle()
                .fill(Color.whimNearBlack.opacity(0.18))
                .frame(width: 28, height: 28)

            Text("connection")
                .instrumentSansFont(12)
                .foregroundStyle(Color.whimNearBlack.opacity(0.6))
        }
    }
}

private struct ReflectionGraphic: View {
    let pulse: Bool

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.whimNearBlack.opacity(0.08))
                .frame(width: 60, height: 42)
                .overlay(
                    Image(systemName: "photo")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.45))
                )

            RoundedRectangle(cornerRadius: 10)
                .fill(Color.whimNearBlack.opacity(0.08))
                .frame(width: 102, height: 42)
                .overlay(
                    HStack(spacing: 5) {
                        Circle().fill(Color.whimNearBlack.opacity(0.3)).frame(width: 4, height: 4)
                        Circle().fill(Color.whimNearBlack.opacity(0.3)).frame(width: 4, height: 4)
                        Circle().fill(Color.whimNearBlack.opacity(0.3)).frame(width: 4, height: 4)
                    }
                )

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundStyle(Color.whimGreen.opacity(0.85))
                .scaleEffect(pulse ? 1.06 : 0.96)
        }
    }
}

private struct ConsistencyGraphic: View {
    let pulse: Bool

    var body: some View {
        HStack(spacing: 7) {
            ForEach(0..<12, id: \.self) { index in
                let active = index % 4 != 0
                RoundedRectangle(cornerRadius: 4)
                    .fill(active ? Color.whimGreen.opacity(0.74) : Color.whimNearBlack.opacity(0.14))
                    .frame(width: 11, height: pulse && active ? 14 : 11)
            }
        }
    }
}

#Preview {
    NavigationStack {
        WhyThisWorksView()
    }
}
