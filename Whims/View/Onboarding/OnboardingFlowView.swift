import SwiftUI

struct OnboardingFlowView: View {
    private enum Step {
        case intro
        case name
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: Step = .intro
    @State private var name: String

    let onComplete: (String) -> Void

    init(initialName: String, onComplete: @escaping (String) -> Void) {
        _name = State(initialValue: initialName)
        self.onComplete = onComplete
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)

            if step == .intro {
                introStep
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            } else {
                nameStep
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }

            Spacer(minLength: 28)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whimBlueBg.ignoresSafeArea())
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: step)
    }

    private var introStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Welcome to Whims")
                .font(.instrumentSerifItalic(44))
                .foregroundStyle(Color.whimNearBlack)

            Text("A tiny daily action. A quick reflection. A gentle rhythm that builds over time.")
                .instrumentSansFont(17)
                .foregroundStyle(Color.whimNearBlack.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)

            Button {
                step = .name
            } label: {
                Text("Continue")
                    .font(.instrumentSansMedium(17))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
            .frame(height: 52)
            .background(
                Capsule()
                    .fill(Color.whimNearBlack)
            )
            .foregroundStyle(.white)
            .padding(.top, 6)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.06), radius: 10, y: 2)
        )
    }

    private var nameStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What should we call you?")
                .font(.instrumentSerif(36))
                .foregroundStyle(Color.whimNearBlack)

            Text("Your name appears in your daily view, and you can change it later in Profile.")
                .instrumentSansFont(15)
                .foregroundStyle(Color.whimNearBlack.opacity(0.68))
                .fixedSize(horizontal: false, vertical: true)

            TextField("Your name", text: $name)
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)
                .instrumentSansFont(20)
                .foregroundStyle(Color.whimNearBlack)
                .padding(.horizontal, 14)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.75))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.whimNearBlack.opacity(0.12), lineWidth: 1)
                        )
                )

            Button {
                onComplete(trimmedName)
            } label: {
                Text("Start using Whims")
                    .font(.instrumentSansMedium(17))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
            .frame(height: 52)
            .background(
                Capsule()
                    .fill(Color.whimNearBlack)
            )
            .foregroundStyle(.white)
            .disabled(trimmedName.isEmpty)
            .opacity(trimmedName.isEmpty ? 0.55 : 1)

            if trimmedName.isEmpty {
                Text("Please enter a name to continue.")
                    .instrumentSansFont(13)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.55))
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.06), radius: 10, y: 2)
        )
    }
}

#Preview {
    OnboardingFlowView(initialName: "") { _ in }
}
