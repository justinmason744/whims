import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// When you first land in the app, before your first "I did it": one sheet, one job. The heading
/// and the button say the same thing, so it reads even if the line in between is skipped.
struct InviteSheet: View {
    let whim: Whim?
    @Environment(AppModel.self) private var app
    @State private var link: URL?

    var body: some View {
        VStack(spacing: Spacing.medium) {
            // Today's whim, and a different character for the friend who joins you.
            HStack(alignment: .bottom, spacing: 4) {
                CharacterView(kind: whim?.kind ?? .stranger, reveal: true)
                    .frame(width: 124, height: 124)
                CharacterView(kind: friendKind, mood: .waiting, reveal: true, revealDelay: 0.6)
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
                .fixedSize(horizontal: false, vertical: true)
            ShareLink(item: link ?? URL(string: "https://whims.app")!, message: Text("Do a small kind thing with me every day on Whims.")) {
                Text("Invite a friend").font(Allo.font(.medium, size: 18, relativeTo: .body)).frame(maxWidth: .infinity).frame(height: 44)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .foregroundStyle(.white)
            .padding(.top, Spacing.small)
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        // A small invitation, not a task: drag it away, no close button.
        .fitSheet()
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
