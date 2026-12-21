import SwiftUI
import WhimsCore
import WhimsUI

/// The Home Screen widget's face. Lives in the app so onboarding, Settings and (later) the
/// widget extension all draw the same thing.
struct WhimWidgetView: View {
    enum Style: String, CaseIterable {
        /// The kind's watercolor fills the widget; the character is drawn in line on top.
        case wash
        /// The day, the whim set larger, and friends who did it.
        case day
        /// Medium: character on the left, whim and friends on the right.
        case medium
    }

    let whim: Whim
    var style: Style = .wash
    var weekday = "Monday"
    var friends: [String] = []

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Text sits on white; the character's own paint is the only watercolor, so washes never stack.
            Color.white
            content
                .padding(style == .medium ? 16 : 15)
        }
        .frame(width: style == .medium ? 364 : 170, height: 170)
        .foregroundStyle(Palette.ink)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    @ViewBuilder private var content: some View {
        switch style {
        case .wash, .day:
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    CharacterView(kind: whim.kind, mood: .waiting, boils: false)
                        .frame(width: 64, height: 64)
                        .offset(x: -10, y: -10)
                    Spacer()
                    Text(weekday)
                        .font(Allo.font(.regular, size: 12, relativeTo: .caption))
                        .foregroundStyle(Palette.ink.opacity(0.45))
                }
                Spacer(minLength: 0)
                Text(whim.text)
                    .font(Allo.font(.medium, size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .lineLimit(3)
                    .minimumScaleFactor(0.85)
                if style == .day { faces.padding(.top, 8) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        case .medium:
            HStack(spacing: 10) {
                CharacterView(kind: whim.kind, mood: .waiting, boils: false)
                    .frame(width: 128, height: 128)
                    .offset(x: -8)
                VStack(alignment: .leading, spacing: 6) {
                    Text(weekday)
                        .font(Allo.font(.regular, size: 12, relativeTo: .caption))
                        .foregroundStyle(Palette.ink.opacity(0.45))
                    Text(whim.text)
                        .font(Allo.font(.medium, size: 19, relativeTo: .headline))
                        .tracking(-0.4)
                        .lineLimit(4)
                        .minimumScaleFactor(0.85)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: .infinity)
        }
    }

    @ViewBuilder private var faces: some View {
        if !friends.isEmpty {
            HStack(spacing: 6) {
                HStack(spacing: -7) {
                    ForEach(friends.prefix(3), id: \.self) { name in
                        Image(name)
                            .resizable()
                            .accessibilityHidden(true)
                            .scaledToFill()
                            .frame(width: 22, height: 22)
                            .clipShape(Circle())
                            .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1.5))
                    }
                }
                Text("\(friends.count) did it")
                    .font(Allo.font(.regular, size: 12, relativeTo: .caption))
                    .foregroundStyle(Palette.ink.opacity(0.7))
            }
        }
    }
}
