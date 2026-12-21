import SwiftUI

struct WhimButton: View {
    enum Style {
        case primary
        case secondary
    }

    let title: String
    var style: Style = .primary
    var icon: String? = nil
    var fullWidth: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.impact(.soft)
            action()
        } label: {
            HStack(spacing: 8) {
                Text(title)
                    .font(.instrumentSansMedium(17))

                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .medium))
                }
            }
            .foregroundStyle(style == .primary ? .white : Color.whimNearBlack)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(height: 52)
            .padding(.horizontal, fullWidth ? 0 : 24)
            .background(
                Capsule()
                    .fill(style == .primary ? Color.whimNearBlack : .clear)
            )
            .overlay(
                Group {
                    if style == .secondary {
                        Capsule()
                            .stroke(Color.whimNearBlack, lineWidth: 1.5)
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: 16) {
        WhimButton(title: "Join 647 others", icon: "arrow.right") {}
        WhimButton(title: "Close", style: .secondary, icon: "xmark") {}
        WhimButton(title: "Compact", style: .primary, fullWidth: false) {}
    }
    .padding(24)
    .background(Color.whimBlueBg)
}
