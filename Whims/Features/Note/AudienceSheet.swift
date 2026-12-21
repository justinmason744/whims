import SwiftUI
import WhimsCore
import WhimsUI

/// Asked once, before the first note is saved. The answer becomes the default; Settings can change it.
struct AudienceSheet: View {
    let onSave: (Audience) -> Void
    @State private var choice: Audience = .friends

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text("Who sees this note?")
                .whimsType(.title2)
                .foregroundStyle(Palette.ink)
                .padding(.bottom, 4)
            option(
                .friends,
                title: "Friends",
                detail: "They see it once they've done today's whim too. No peeking.",
                symbol: "person.2.fill"
            )
            option(.onlyMe, title: "Only me", detail: "Tucked away in your calendar, just for you.", symbol: "lock.fill")
            Button {
                onSave(choice)
            } label: {
                Text("Save note")
                    .font(Allo.font(.medium, size: 18, relativeTo: .body))
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
            }
            .buttonStyle(.glassProminent)
            .tint(Palette.ink)
            .foregroundStyle(.white)
            .controlSize(.large)
            .padding(.top, 4)
        }
        .padding(.horizontal, Spacing.xLarge)
        .padding(.top, Spacing.large)
        .padding(.bottom, Spacing.small)
        .fitSheet()
        .sensoryFeedback(.selection, trigger: choice)
    }

    private func option(_ audience: Audience, title: String, detail: String, symbol: String) -> some View {
        let isOn = choice == audience
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) { choice = audience }
        } label: {
            HStack(spacing: Spacing.small) {
                Image(systemName: symbol)
                    .font(.system(size: 17))
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).whimsType(.bodyLarge).fontWeight(.medium)
                    Text(detail)
                        .whimsType(.caption)
                        .foregroundStyle(Palette.ink.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, 14)
            // The outline alone marks the choice: no radio circles.
            .background(
                Color.white.opacity(isOn ? 0.8 : 0.35),
                in: RoundedRectangle(cornerRadius: Radius.medium, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: Radius.medium, style: .continuous)
                    .strokeBorder(Palette.ink.opacity(isOn ? 0.9 : 0), lineWidth: 1.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
