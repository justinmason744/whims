import SwiftUI

struct WhimPaperCard: View {
    let text: String
    var isCompleted: Bool = false
    var fontSize: CGFloat = 28
    var alignment: Alignment = .leading

    var body: some View {
        Text(text)
            .font(.instrumentSerif(fontSize))
            .foregroundStyle(Color.whimNearBlack.opacity(isCompleted ? 0.72 : 1))
            .strikethrough(isCompleted, color: Color.whimNearBlack.opacity(0.7))
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: alignment)
            .padding(.top, 24)
            .padding(.bottom, 34)
            .padding(.horizontal, 20)
            .background(
                RippedBottomPaperShape()
                    .fill(Color.whimPaper)
            )
            .overlay(
                RippedBottomPaperShape()
                    .stroke(Color.whimNearBlack.opacity(0.11), lineWidth: 0.8)
            )
            .shadow(color: .black.opacity(0.1), radius: 8, y: 3)
    }
}

struct RippedBottomPaperShape: Shape {
    private let tearDepth: CGFloat = 13

    // Matches the top ripped paper profile used in Past Whims cards.
    private let tornProfileBottom: [(x: CGFloat, depth: CGFloat)] = [
        (0.000, 0.00), (0.031, 0.90), (0.063, 0.00), (0.094, 0.88),
        (0.125, 0.00), (0.156, 0.92), (0.188, 0.00), (0.219, 0.87),
        (0.250, 0.00), (0.281, 0.94), (0.313, 0.00), (0.344, 0.89),
        (0.375, 0.00), (0.406, 0.91), (0.438, 0.00), (0.469, 0.86),
        (0.500, 0.00), (0.531, 0.93), (0.563, 0.00), (0.594, 0.90),
        (0.625, 0.00), (0.656, 0.88), (0.688, 0.00), (0.719, 0.92),
        (0.750, 0.00), (0.781, 0.87), (0.813, 0.00), (0.844, 0.94),
        (0.875, 0.00), (0.906, 0.89), (0.938, 0.00), (0.969, 0.91),
        (1.000, 0.00)
    ]

    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 16
        let baseline = rect.height - tearDepth

        var path = Path()
        path.move(to: CGPoint(x: 0, y: radius))
        path.addQuadCurve(to: CGPoint(x: radius, y: 0), control: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.width - radius, y: 0))
        path.addQuadCurve(to: CGPoint(x: rect.width, y: radius), control: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: baseline))

        for tooth in tornProfileBottom.reversed() {
            path.addLine(to: CGPoint(
                x: tooth.x * rect.width,
                y: baseline + tooth.depth * tearDepth
            ))
        }

        path.addLine(to: CGPoint(x: 0, y: radius))
        path.closeSubpath()
        return path
    }
}
