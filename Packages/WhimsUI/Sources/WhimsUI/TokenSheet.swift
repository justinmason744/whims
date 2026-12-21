import SwiftUI
import WhimsCore

/// A sheet of every design token: ink, the ground, kind and feeling paints, and the Allo scale.
/// Used to check tokens against the board, and as the first snapshot-tested view.
public struct TokenSheet: View {
    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xLarge) {
                section("Ink") {
                    HStack(spacing: Spacing.xSmall) {
                        chip(Palette.ink)
                        chip(Palette.inkSecondary)
                        chip(Palette.inkTertiary)
                        chip(Palette.separator)
                    }
                }
                section("Ground and hold") {
                    ramp(Palette.ground, label: "Ground")
                    ramp(Palette.hold, label: "Hold")
                }
                section("Kinds") {
                    ForEach(Kind.allCases, id: \.self) { kind in
                        ramp(Palette.ramp(for: kind), label: kind.label)
                    }
                }
                section("Feelings") {
                    ForEach(FeelingPreset.allCases, id: \.self) { feeling in
                        ramp(Palette.ramp(for: feeling), label: feeling.rawValue.capitalized)
                    }
                }
                section("Type") {
                    ForEach(Typography.all, id: \.self) { style in
                        Text("\(style.name) · Text a friend you miss")
                            .whimsType(style)
                            .foregroundStyle(.primary)
                    }
                }
            }
            .padding(Spacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text(title).whimsType(.title2)
            content()
        }
    }

    private func ramp(_ ramp: Ramp, label: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxSmall) {
            Text(label)
                .whimsType(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 0) {
                ForEach(Array(ramp.stops.enumerated()), id: \.offset) { _, color in
                    color.frame(height: 28)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Radius.small / 2, style: .continuous))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    private func chip(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: Radius.small / 2, style: .continuous)
            .fill(color)
            .frame(width: 44, height: 28)
    }
}

private extension Kind {
    var label: String {
        switch self {
        case .reachOut: "Reach out"
        case .sayIt: "Say it"
        case .stranger: "Stranger"
        case .share: "Share"
        case .wander: "Wander"
        }
    }
}

#Preview {
    TokenSheet()
}
