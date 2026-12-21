import SwiftUI

struct EmojiPicker: View {
    @Binding var selected: Feeling?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(Feeling.all, id: \.self) { feeling in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        selected = feeling
                    }
                    Haptics.light()
                } label: {
                    VStack(spacing: 4) {
                        Text(feeling.emoji)
                            .font(.system(size: 28))
                            .frame(width: 52, height: 52)
                            .background(
                                Circle()
                                    .fill(selected == feeling
                                          ? Color.whimNearBlack.opacity(0.1)
                                          : Color.whimNearBlack.opacity(0.04))
                            )

                        Text(feeling.label)
                            .instrumentSansFont(11)
                            .foregroundStyle(Color.whimNearBlack.opacity(0.6))
                    }
                    .opacity(selected == nil || selected == feeling ? 1.0 : 0.4)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
