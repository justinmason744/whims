import SwiftUI

/// A sheet exactly as tall as its content, on the system's Liquid Glass sheet, with a drag bar.
/// No dead space under the last button, whatever the copy length or text size.
private struct FitSheet: ViewModifier {
    @State private var height: CGFloat = 300

    func body(content: Content) -> some View {
        content
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
            .presentationDetents([.height(height)])
            .presentationDragIndicator(.visible)
    }
}

extension View {
    func fitSheet() -> some View { modifier(FitSheet()) }
}
