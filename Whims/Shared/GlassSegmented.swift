import SwiftUI
import WhimsUI

/// A segmented control with an icon and a word in each segment. iOS's own control shows one or the
/// other, so this matches its look instead: a glass track, a white thumb that slides, a tick.
struct GlassSegmented<Value: Hashable>: View {
    struct Segment {
        let value: Value
        let title: String
        let symbol: String
    }

    @Binding var selection: Value
    let segments: [Segment]
    @Namespace private var thumb

    var body: some View {
        HStack(spacing: 0) {
            ForEach(segments, id: \.value) { segment in
                let isOn = segment.value == selection
                Button {
                    withAnimation(.spring(duration: 0.35, bounce: 0.18)) { selection = segment.value }
                } label: {
                    Label(segment.title, systemImage: segment.symbol)
                        .whimsType(.bodyMedium)
                        .fontWeight(isOn ? .medium : .regular)
                        .foregroundStyle(Palette.ink.opacity(isOn ? 1 : 0.6))
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background {
                            if isOn {
                                Capsule()
                                    .fill(.white)
                                    .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                                    .matchedGeometryEffect(id: "thumb", in: thumb)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(3)
        .glassEffect(.regular, in: .capsule)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
