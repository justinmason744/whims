import SwiftUI
import WhimsData
import WhimsUI

/// Offered once, after the first done day. Whims works without an account; an account is what lets
/// friends see your notes and keeps your days if you lose your phone.
struct SignInSheet: View {
    let model: TodayModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Spacing.large) {
            CharacterView(kind: .reachOut, mood: .done, reveal: true, revealDelay: 0.35)
                .frame(width: 96, height: 80)
                .padding(.top, Spacing.large)
            VStack(spacing: Spacing.small) {
                Text("Let friends see your notes")
                    .whimsType(.title2)
                    .multilineTextAlignment(.center)
                Text(
                    "Right now your days live only on this phone, and your notes stay private. "
                        + "With an account, friends can see them and your days are backed up."
                )
                .whimsType(.bodyMedium)
                .foregroundStyle(Palette.ink.opacity(0.65))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Palette.ink)
            VStack(spacing: 10) {
                Button {
                    signIn(.apple)
                } label: {
                    Label("Continue with Apple", systemImage: "apple.logo")
                        .whimsType(.bodyLarge)
                        .frame(maxWidth: .infinity)
                        .frame(height: 30)
                }
                .buttonStyle(.glassProminent)
                .tint(Palette.ink)
                .foregroundStyle(.white)
                Button {
                    signIn(.google)
                } label: {
                    HStack(spacing: 8) {
                        Image("google_g")
                            .resizable()
                            .frame(width: 18, height: 18)
                            .accessibilityHidden(true)
                        Text("Continue with Google")
                            .whimsType(.bodyLarge)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 30)
                }
                .buttonStyle(.glass)
                .foregroundStyle(Palette.ink)
                Button("Not now, keep it on this phone") { dismiss() }
                    .whimsType(.bodyMedium)
                    .foregroundStyle(Palette.ink.opacity(0.6))
                    .padding(.top, Spacing.xxSmall)
            }
            .controlSize(.large)
        }
        .padding(.horizontal, Spacing.xLarge)
        .presentationDetents([.height(500)])
        .presentationBackground(.regularMaterial)
        .presentationDragIndicator(.visible)
    }

    private func signIn(_ provider: SignInProvider) {
        Task {
            await model.signIn(with: provider)
            dismiss()
        }
    }
}
