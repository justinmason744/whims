import SwiftUI

/// A sheet exactly as tall as its content, on the system's Liquid Glass sheet, with a drag bar.
/// No dead space under the last button, whatever the copy length or text size. A light ground
/// tint sits inside the glass so busy photos behind it never compete with the buttons.
private struct FitSheet: ViewModifier {
    @State private var height: CGFloat = 300

    func body(content: Content) -> some View {
        content
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
            .background {
                Color.white.opacity(0.5).ignoresSafeArea()
            }
            .presentationDetents([.height(height)])
            .presentationDragIndicator(.visible)
    }
}

extension View {
    func fitSheet() -> some View { modifier(FitSheet()) }
}
