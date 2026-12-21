import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// When you first land in the app, before your first "I did it": one sheet, one job. The heading
/// and the button say the same thing, so it reads even if the line in between is skipped.
struct InviteSheet: View {
    let whim: Whim?
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var app
    @State private var link: URL?

    var body: some View {
        VStack(spacing: Spacing.medium) {
            // Today's whim, and a friend's character still in pencil until they join.
            HStack(alignment: .bottom, spacing: 4) {
                CharacterView(kind: whim?.kind ?? .stranger, reveal: true)
                    .frame(width: 124, height: 124)
                CharacterView(kind: friendKind, mood: .waiting, grey: true, painted: false, reveal: true, revealDelay: 0.6)
                    .frame(width: 108, height: 108)
                    .opacity(0.7)
            }
            .padding(.top, Spacing.large)
            Text("Whims are better with a friend.")
                .whimsType(.whim)
            Text("You'll see each other's notes once you've both done the day's whim.")
                .whimsType(.bodyLarge)
                .foregroundStyle(Palette.ink.opacity(0.6))
                .padding(.horizontal, Spacing.small)
            Spacer(minLength: 0)
            ShareLink(item: link ?? URL(string: "https://whims.app")!, message: Text("Do a small kind thing with me every day on Whims.")) {
                Text("Invite a friend").whimsType(.bodyLarge).frame(maxWidth: .infinity).frame(height: 40)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .foregroundStyle(.white)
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
        .presentationBackground(.regularMaterial)
        .task { link = await app.services.account.inviteLink() }
    }

    /// A different character from today's, so the two read as two people.
    private var friendKind: Kind {
        Kind.allCases.first { $0 != (whim?.kind ?? .stranger) && $0 != .share } ?? .wander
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
