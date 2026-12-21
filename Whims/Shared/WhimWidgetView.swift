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
        let ramp = Palette.ramp(for: whim.kind)
        ZStack(alignment: .topLeading) {
            Color(white: 0.985)
            WatercolorWash(ramp, seed: whim.text.count % 7 + 2)
                .opacity(style == .day ? 0.5 : 0.7)
            content(ramp)
                .padding(style == .medium ? 16 : 15)
        }
        .frame(width: style == .medium ? 364 : 170, height: 170)
        .foregroundStyle(Palette.ink)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    @ViewBuilder private func content(_ ramp: Ramp) -> some View {
        switch style {
        case .wash:
            VStack(alignment: .leading, spacing: 0) {
                CharacterView(kind: whim.kind, mood: .waiting, boils: false, painted: false)
                    .frame(width: 58, height: 58)
                    .offset(x: -8, y: -6)
                Spacer(minLength: 0)
                Text(whim.text)
                    .font(Allo.font(.medium, size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .lineLimit(3)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        case .day:
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top) {
                    Text(weekday)
                        .font(Allo.font(.medium, size: 13, relativeTo: .caption))
                        .foregroundStyle(Palette.ink.opacity(0.55))
                    Spacer()
                    CharacterView(kind: whim.kind, mood: .waiting, boils: false)
                        .frame(width: 44, height: 44)
                        .offset(x: 8, y: -10)
                }
                Text(whim.text)
                    .font(Allo.font(.medium, size: 17, relativeTo: .headline))
                    .tracking(-0.35)
                    .lineLimit(3)
                    .minimumScaleFactor(0.85)
                    .offset(y: -12)
                Spacer(minLength: 0)
                faces
            }
        case .medium:
            HStack(spacing: 14) {
                CharacterView(kind: whim.kind, mood: .waiting, boils: false, painted: false)
                    .frame(width: 120, height: 120)
                VStack(alignment: .leading, spacing: 6) {
                    Text(weekday)
                        .font(Allo.font(.medium, size: 13, relativeTo: .caption))
                        .foregroundStyle(Palette.ink.opacity(0.55))
                    Text(whim.text)
                        .font(Allo.font(.medium, size: 19, relativeTo: .headline))
                        .tracking(-0.4)
                        .lineLimit(3)
                    Spacer(minLength: 0)
                    faces
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    @ViewBuilder private var faces: some View {
        if !friends.isEmpty {
            HStack(spacing: 6) {
                HStack(spacing: -7) {
                    ForEach(friends.prefix(3), id: \.self) { name in
                        Image(name)
                            .resizable()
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
