import SwiftUI
import WhimsCore
import WhimsUI

/// Asked once, before the first note is saved. The answer becomes the default; Settings can change it.
struct AudienceSheet: View {
    let onSave: (Audience) -> Void
    @State private var choice: Audience = .friends

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.large) {
            Text("Who sees this note?")
                .whimsType(.title2)
                .foregroundStyle(Palette.ink)
            HStack(spacing: Spacing.small) {
                option(.friends, title: "Friends", detail: "Friends see it once they've done today's whim too", symbol: "person.2")
                option(.onlyMe, title: "Only me", detail: "It stays in your calendar", symbol: "lock")
            }
            Button {
                onSave(choice)
            } label: {
                Text("Save note")
                    .whimsType(.bodyLarge)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.glassProminent)
            .foregroundStyle(.white)
            .controlSize(.large)
            Text("You can change this later in Settings.")
                .whimsType(.caption)
                .foregroundStyle(Palette.inkSecondary)
                .frame(maxWidth: .infinity)
        }
        .padding(Spacing.xLarge)
        .presentationDetents([.height(380)])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.selection, trigger: choice)
    }

    private func option(_ audience: Audience, title: String, detail: String, symbol: String) -> some View {
        let isOn = choice == audience
        return Button {
            choice = audience
        } label: {
            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Image(systemName: symbol)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
                Text(title).whimsType(.bodyLarge).fontWeight(.medium)
                Text(detail)
                    .whimsType(.caption)
                    .foregroundStyle(Palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
            .padding(Spacing.medium)
            .background(.white.opacity(isOn ? 0.95 : 0.6), in: RoundedRectangle(cornerRadius: Radius.medium, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.medium, style: .continuous)
                    .strokeBorder(Palette.ink, lineWidth: isOn ? 2 : 0)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
