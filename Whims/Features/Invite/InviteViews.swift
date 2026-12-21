import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// After your first whim, if you have no friends yet: one sheet, one job. The heading and the
/// button say the same thing, so it reads even if the line in between is skipped.
struct InviteSheet: View {
    let whim: Whim?
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var app
    @State private var link: URL?

    var body: some View {
        VStack(spacing: Spacing.medium) {
            HStack(spacing: -18) {
                CharacterView(kind: whim?.kind ?? .stranger, mood: .done, feeling: .giddy)
                    .frame(width: 130, height: 130)
                EmptySeat(size: 64)
                    .offset(y: 26)
            }
            .padding(.top, Spacing.large)
            Text("Whims are better with a friend.")
                .whimsType(.whim)
            Text("You did your first one. Who would do tomorrow's with you?")
                .whimsType(.bodyLarge)
                .foregroundStyle(Palette.ink.opacity(0.7))
                .padding(.horizontal, Spacing.small)
            Spacer(minLength: 0)
            if let link {
                ShareLink(item: link, message: Text("Do a small kind thing with me every day on Whims.")) {
                    Text("Invite a friend").whimsType(.bodyLarge).frame(maxWidth: .infinity).frame(height: 40)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                .foregroundStyle(.white)
            }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .overlay(alignment: .topTrailing) {
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .padding(16)
        }
        .presentationDetents([.height(470)])
        .task { link = await app.services.account.inviteLink() }
    }
}

/// Onboarding: your character and an empty seat next to it.
struct InviteFriendStep: View {
    let height: CGFloat
    @State private var shown = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 26) {
                VStack(spacing: 10) {
                    CharacterView(kind: .reachOut, mood: .done, reveal: shown).frame(width: 128, height: 128)
                    FriendFace(size: 44) { Image("a_justin").resizable().scaledToFill().accessibilityHidden(true) }
                }
                VStack(spacing: 10) {
                    // Your friend's own character, still in pencil until they join.
                    CharacterView(kind: .share, mood: .waiting, grey: true, painted: false)
                        .frame(width: 128, height: 128)
                        .opacity(shown ? 0.6 : 0)
                        .scaleEffect(shown ? 1 : 0.9)
                        .animation(.spring(duration: 0.9, bounce: 0.2).delay(0.7), value: shown)
                    EmptySeat(size: 44)
                        .opacity(shown ? 1 : 0)
                        .animation(.easeOut(duration: 0.6).delay(1), value: shown)
                }
            }
            .frame(height: min(420, height * 0.48))
            .padding(.top, max(40, height * 0.08))
            VStack(spacing: 10) {
                Text("Whims are better with a friend.").whimsType(.whim)
                Text("You'll see each other's notes once you've both done the day's whim.")
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink.opacity(0.7))
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            Spacer()
        }
        .foregroundStyle(Palette.ink)
        .onAppear { shown = true }
        .accessibilityElement(children: .combine)
    }
}

/// A friend who isn't here yet: an ink ring with a plus.
struct EmptySeat: View {
    let size: CGFloat

    var body: some View {
        FriendFace(size: size) {
            ZStack {
                Color.white.opacity(0.4)
                Image(systemName: "plus").font(.system(size: size * 0.34, weight: .medium))
            }
        }
        .accessibilityHidden(true)
    }
}
