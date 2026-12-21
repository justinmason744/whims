import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// What friends see, said plainly: they always see that you did the whim; your note (photo, line,
/// feeling) goes to whoever you choose. The choice here is the default; each note can differ.
struct NotePrivacyView: View {
    @Environment(\.services) private var services
    @State private var account = Account(me: FakeBackend.justin)
    @State private var whim: Whim?

    private var choice: Audience { account.defaultAudience ?? .friends }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xLarge) {
                VStack(alignment: .leading, spacing: Spacing.small) {
                    Text("Friends always see")
                        .whimsType(.title2)
                    HStack(spacing: 10) {
                        FriendFace(size: 36) { RefImage(ref: account.me.avatar) }
                        Text("\(account.me.firstName) \(whim?.done ?? "did today's whim")")
                            .whimsType(.bodyMedium)
                        Spacer(minLength: 0)
                        if let whim {
                            CharacterView(kind: whim.kind, mood: .done, boils: false)
                                .frame(width: 40, height: 40)
                        }
                    }
                    .padding(Spacing.medium)
                    .background(.white, in: RoundedRectangle(cornerRadius: Radius.large, style: .continuous))
                    Text("Just that you did it. Never where you were or who it was for.")
                        .whimsType(.caption)
                        .foregroundStyle(Palette.ink.opacity(0.6))
                }

                VStack(alignment: .leading, spacing: Spacing.small) {
                    Text("Your notes go to")
                        .whimsType(.title2)
                    Text("Your photo, your line and your feeling.")
                        .whimsType(.bodyMedium)
                        .foregroundStyle(Palette.ink.opacity(0.6))
                    HStack(spacing: Spacing.small) {
                        option(.friends, title: "Friends", detail: "Once they've done that day's whim too", symbol: "person.2.fill")
                        option(.onlyMe, title: "Only me", detail: "Kept in your calendar", symbol: "lock.fill")
                    }
                    .padding(.top, 4)
                }

                Label {
                    Text("This is the default for new notes. To change one note, tap ••• on it in Today.")
                        .whimsType(.caption)
                } icon: {
                    Image(systemName: "hand.point.up.left").accessibilityHidden(true)
                }
                .foregroundStyle(Palette.ink.opacity(0.6))
            }
            .padding(Spacing.medium)
            .foregroundStyle(Palette.ink)
        }
        .background(Ground())
        .navigationTitle("Who sees what")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: account.defaultAudience)
        .task {
            account = await services.account.account()
            whim = services.schedule.dailyWhims(for: WhimDay(now: .now)).main
        }
    }

    private func option(_ audience: Audience, title: String, detail: String, symbol: String) -> some View {
        let isOn = choice == audience
        return Button {
            account.defaultAudience = audience
            Task { try? await services.account.setDefaultAudience(audience) }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: symbol).font(.system(size: 17)).accessibilityHidden(true)
                    Spacer()
                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isOn ? Palette.ink : Palette.ink.opacity(0.25))
                        .accessibilityHidden(true)
                }
                Text(title).whimsType(.bodyLarge).fontWeight(.medium)
                Text(detail)
                    .whimsType(.caption)
                    .foregroundStyle(Palette.ink.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
            .padding(Spacing.medium)
            .background(.white, in: RoundedRectangle(cornerRadius: Radius.large, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.large, style: .continuous)
                    .strokeBorder(Palette.ink.opacity(isOn ? 0.9 : 0), lineWidth: 1.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
