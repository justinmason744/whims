import SwiftUI
import WhimsCore
import WhimsUI

/// How every whim so far has felt: one watercolor bar, a block per feeling sized by how often,
/// with a key. The key has a few layouts while we pick one.
struct FeelingsSummary: View {
    enum KeyStyle: String, CaseIterable {
        /// Names and counts sit inside the blocks that have room.
        case inline
        /// Each feeling's face stands on its block; counts underneath.
        case faces
        /// A quiet two-column legend with tabular counts.
        case legend
        /// One plain sentence, each feeling underlined in its paint.
        case sentence

        static var current: KeyStyle {
            UserDefaults.standard.string(forKey: "whims.feelingsKey").flatMap(KeyStyle.init(rawValue:)) ?? .faces
        }
    }

    let counts: [(feeling: FeelingPreset, count: Int)]
    var style: KeyStyle = .current

    private var total: Int { counts.map(\.count).reduce(0, +) }

    var body: some View {
        if total > 0 {
            VStack(alignment: .leading, spacing: 10) {
                switch style {
                case .inline: inlineBar
                case .faces: facesBar
                case .legend:
                    bar(height: 22)
                    legend
                case .sentence:
                    bar(height: 14)
                    sentence
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(counts.map { "\($0.feeling.rawValue) \($0.count)" }.joined(separator: ", "))
        }
    }

    // MARK: The bar

    private func widths(in width: CGFloat, gap: CGFloat) -> [CGFloat] {
        let usable = width - gap * CGFloat(max(0, counts.count - 1))
        return counts.map { usable * CGFloat($0.count) / CGFloat(total) }
    }

    private func bar(height: CGFloat) -> some View {
        GeometryReader { proxy in
            HStack(spacing: 3) {
                ForEach(Array(zip(counts.indices, widths(in: proxy.size.width, gap: 3))), id: \.0) { index, width in
                    PaintBlock(Palette.ramp(for: counts[index].feeling), seed: index * 7 + 3)
                        .frame(width: width, height: height)
                        .popIn(index)
                }
            }
        }
        .frame(height: height)
    }

    // MARK: Inline

    private var inlineBar: some View {
        GeometryReader { proxy in
            HStack(spacing: 3) {
                ForEach(Array(zip(counts.indices, widths(in: proxy.size.width, gap: 3))), id: \.0) { index, width in
                    let item = counts[index]
                    PaintBlock(Palette.ramp(for: item.feeling), seed: index * 7 + 3)
                        .frame(width: width, height: 44)
                        .overlay(alignment: .leading) {
                            VStack(alignment: .leading, spacing: 0) {
                                if width > 64 {
                                    Text(item.feeling.rawValue.capitalized).whimsType(.caption)
                                }
                                Text("\(item.count)")
                                    .font(Allo.font(.medium, size: 15, relativeTo: .subheadline))
                                    .monospacedDigit()
                            }
                            .foregroundStyle(Palette.ramp(for: item.feeling).deep)
                            .padding(.leading, 9)
                        }
                        .popIn(index)
                }
            }
        }
        .frame(height: 44)
    }

    // MARK: Faces

    private var facesBar: some View {
        GeometryReader { proxy in
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(Array(zip(counts.indices, widths(in: proxy.size.width, gap: 3))), id: \.0) { index, width in
                    let item = counts[index]
                    VStack(spacing: 2) {
                        CharacterView(
                            kind: Kind.allCases[index % Kind.allCases.count],
                            mood: .done,
                            feeling: item.feeling,
                            boils: false,
                            painted: false
                        )
                        .frame(width: 38, height: 38)
                        .opacity(width >= 36 ? 1 : 0)
                        .popIn(index, from: 0.6)
                        PaintBlock(Palette.ramp(for: item.feeling), seed: index * 7 + 3)
                            .frame(width: width, height: 12)
                            .popIn(index)
                        HStack(spacing: 3) {
                            Text(item.feeling.rawValue.capitalized)
                                .foregroundStyle(Palette.ink.opacity(0.6))
                            Text("\(item.count)").monospacedDigit()
                        }
                        .whimsType(.caption)
                        .lineLimit(1)
                        .fixedSize()
                        .opacity(width > 44 ? 1 : 0)
                        .padding(.top, 4)
                    }
                    .frame(width: width)
                }
            }
        }
        .frame(height: 80)
    }

    // MARK: Legend

    private var legend: some View {
        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 8) {
            ForEach(Array(stride(from: 0, to: counts.count, by: 2)), id: \.self) { row in
                GridRow {
                    legendItem(row)
                    if row + 1 < counts.count { legendItem(row + 1) } else { Color.clear.gridCellUnsizedAxes([.horizontal, .vertical]) }
                }
            }
        }
        .padding(.top, 6)
    }

    private func legendItem(_ index: Int) -> some View {
        let item = counts[index]
        return HStack(spacing: 8) {
            PaintBlock(Palette.ramp(for: item.feeling), seed: index * 7 + 3)
                .frame(width: 14, height: 10)
            Text(item.feeling.rawValue.capitalized).whimsType(.bodyMedium)
            Spacer(minLength: 6)
            Text("\(item.count)")
                .whimsType(.bodyMedium)
                .monospacedDigit()
                .foregroundStyle(Palette.ink.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .popIn(index)
    }

    // MARK: Sentence

    private var sentence: some View {
        // "Mostly giddy, often proud and relieved, sometimes brave and lucky."
        let feelings = counts.map(\.feeling)
        let groups = [
            ("Mostly", Array(feelings.prefix(1))),
            ("often", Array(feelings.dropFirst().prefix(2))),
            ("sometimes", Array(feelings.dropFirst(3)))
        ].filter { !$0.1.isEmpty }
        var tokens: [(String, FeelingPreset?)] = []
        for (groupIndex, group) in groups.enumerated() {
            tokens.append((group.0, nil))
            for (index, feeling) in group.1.enumerated() {
                if index > 0 { tokens.append(("and", nil)) }
                let last = index == group.1.count - 1
                let mark = last ? (groupIndex == groups.count - 1 ? "." : ",") : ""
                tokens.append((feeling.rawValue + mark, feeling))
            }
        }
        return WrapFlow(spacing: 6, lineSpacing: 10) {
            ForEach(Array(tokens.enumerated()), id: \.offset) { index, token in
                if let feeling = token.1 {
                    Text(token.0)
                        .background(alignment: .bottom) {
                            PaintBlock(Palette.ramp(for: feeling), seed: index * 3 + 2)
                                .frame(height: 10)
                                .offset(y: 3)
                        }
                        .popIn(index)
                } else {
                    Text(token.0).foregroundStyle(Palette.ink.opacity(0.55))
                }
            }
        }
        .whimsType(.title2)
        .padding(.top, 2)
    }
}

/// Lays children out like words, wrapping at the edge.
struct WrapFlow: Layout {
    var spacing: CGFloat
    var lineSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        return CGSize(width: width, height: arrange(subviews, width: width).height)
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        for (index, point) in arrange(subviews, width: bounds.width).points.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (points: [CGPoint], height: CGFloat) {
        var points: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var line: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                x = 0
                y += line + lineSpacing
                line = 0
            }
            points.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            line = max(line, size.height)
        }
        return (points, y + line)
    }
}
