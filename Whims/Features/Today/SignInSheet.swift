import SwiftUI
import WhimsData
import WhimsUI

/// Offered once, after the first done day. Whims works without an account; signing in keeps days safe
/// and lets friends see your notes.
struct SignInSheet: View {
    let model: TodayModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Spacing.large) {
            CharacterView(kind: .reachOut, mood: .done)
                .frame(width: 88, height: 88)
                .padding(.top, Spacing.large)
            Text("Keep your days and\nsee friends' notes")
                .whimsType(.title2)
                .multilineTextAlignment(.center)
                .foregroundStyle(Palette.ink)
            VStack(spacing: Spacing.small) {
                Button {
                    signIn(.apple)
                } label: {
                    Label("Continue with Apple", systemImage: "apple.logo")
                        .whimsType(.bodyLarge)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.glassProminent)
                .foregroundStyle(.white)
                Button {
                    signIn(.google)
                } label: {
                    Text("Continue with Google")
                        .whimsType(.bodyLarge)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.glass)
                Button("Not now") { dismiss() }
                    .whimsType(.bodyMedium)
                    .padding(.top, Spacing.xxSmall)
            }
            .controlSize(.large)
            .foregroundStyle(Palette.ink)
        }
        .padding(.horizontal, Spacing.xLarge)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }

    private func signIn(_ provider: SignInProvider) {
        Task {
            await model.signIn(with: provider)
            dismiss()
        }
    }
}
