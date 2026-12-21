#if DEBUG
import SwiftUI
import WhimsCore
import WhimsUI

// MARK: - A. Ask after the first whim: the moment it feels good, offer to share it

struct InviteAfterFirst: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Ground()
            VStack(spacing: Spacing.medium) {
                HStack(spacing: -18) {
                    CharacterView(kind: .stranger, mood: .done, feeling: .giddy)
                        .frame(width: 130, height: 130)
                    FriendFace(size: 64) {
                        ZStack {
                            Color.white.opacity(0.4)
                            Image(systemName: "plus").font(.system(size: 22, weight: .medium))
                        }
                    }
                    .offset(y: 26)
                }
                .padding(.top, 8)
                Text("You did your first whim.").whimsType(.whim)
                Text("Who would do tomorrow's with you? Friends see your notes once they've done the whim too.")
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                Button {} label: {
                    Text("Send an invite").whimsType(.bodyLarge).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 40)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                .padding(.top, 8)
                Text("Not now").whimsType(.bodyLarge).frame(height: 36)
            }
            .padding(24)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity)
            .background(.regularMaterial, in: UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34))
            .ignoresSafeArea(edges: .bottom)
        }
        .foregroundStyle(Palette.ink)
    }
}

// MARK: - B. A step in onboarding: an empty seat next to yours

struct InviteStep: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 26) {
                VStack(spacing: 10) {
                    CharacterView(kind: .reachOut, mood: .done).frame(width: 128, height: 128)
                    FriendFace(size: 44) { Image("a_justin").resizable().scaledToFill() }
                }
                VStack(spacing: 10) {
                    CharacterView(kind: .reachOut, mood: .waiting, grey: true, painted: false)
                        .frame(width: 128, height: 128)
                        .opacity(0.6)
                    FriendFace(size: 44) {
                        ZStack {
                            Color.white.opacity(0.4)
                            Image(systemName: "plus").font(.system(size: 16, weight: .medium))
                        }
                    }
                }
            }
            .frame(height: 420)
            .padding(.top, 80)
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
    }
}
#endif
