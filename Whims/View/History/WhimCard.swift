import SwiftUI

// MARK: - Torn Paper Shapes
//
// 32 evenly-spaced teeth at ~13pt deep each — tight and uniform like a perforated tear,
// matching the WhimPaperCard reference on the home screen.
// Two distinct tip-height sequences so bottom and top edges don't mirror each other.

private let tearDepth: CGFloat = 13
//@State private var floatTop = false
//@State private var floatPhoto = false
//@State private var floatBottom = false

/// Bottom edge profile — teeth point DOWN (top paper).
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

/// Top edge profile — teeth point UP (bottom paper). Different tip heights so the
/// edges don't create a mirror-lattice pattern when the papers overlap.
private let tornProfileTop: [(x: CGFloat, depth: CGFloat)] = [
    (0.000, 0.00), (0.031, 0.88), (0.063, 0.00), (0.094, 0.92),
    (0.125, 0.00), (0.156, 0.87), (0.188, 0.00), (0.219, 0.91),
    (0.250, 0.00), (0.281, 0.89), (0.313, 0.00), (0.344, 0.94),
    (0.375, 0.00), (0.406, 0.86), (0.438, 0.00), (0.469, 0.90),
    (0.500, 0.00), (0.531, 0.92), (0.563, 0.00), (0.594, 0.87),
    (0.625, 0.00), (0.656, 0.93), (0.688, 0.00), (0.719, 0.88),
    (0.750, 0.00), (0.781, 0.91), (0.813, 0.00), (0.844, 0.89),
    (0.875, 0.00), (0.906, 0.94), (0.938, 0.00), (0.969, 0.90),
    (1.000, 0.00)
]

/// Paper with rounded top corners and a tight perforated torn bottom edge
struct TornBottomPaper: Shape {
    func path(in rect: CGRect) -> Path {
        let cr: CGFloat = 16
        let baseline = rect.height - tearDepth
        var path = Path()

        path.move(to: CGPoint(x: 0, y: cr))
        path.addQuadCurve(to: CGPoint(x: cr, y: 0), control: .zero)
        path.addLine(to: CGPoint(x: rect.width - cr, y: 0))
        path.addQuadCurve(to: CGPoint(x: rect.width, y: cr),
                          control: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: baseline))

        // Tight teeth — straight lines, right → left
        for tooth in tornProfileBottom.reversed() {
            path.addLine(to: CGPoint(
                x: tooth.x * rect.width,
                y: baseline + tooth.depth * tearDepth
            ))
        }

        path.addLine(to: CGPoint(x: 0, y: cr))
        path.closeSubpath()
        return path
    }
}

/// Paper with a tight perforated torn top edge and rounded bottom corners
private struct TornTopPaper: Shape {
    func path(in rect: CGRect) -> Path {
        let cr: CGFloat = 16
        let baseline = tearDepth
        var path = Path()

        path.move(to: CGPoint(x: 0, y: baseline))

        // Tight teeth — straight lines, left → right
        for tooth in tornProfileTop {
            path.addLine(to: CGPoint(
                x: tooth.x * rect.width,
                y: baseline - tooth.depth * tearDepth
            ))
        }

        path.addLine(to: CGPoint(x: rect.width, y: rect.height - cr))
        path.addQuadCurve(to: CGPoint(x: rect.width - cr, y: rect.height),
                          control: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: cr, y: rect.height))
        path.addQuadCurve(to: CGPoint(x: 0, y: rect.height - cr),
                          control: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: baseline))
        path.closeSubpath()
        return path
    }
}

// MARK: - WhimCard

struct WhimCard: View {
    let completed: CompletedWhim
    var dateTextColor: Color = Color.whimNearBlack

    private var whim: Whim? {
        WhimProvider.allWhims.first(where: { $0.id == completed.whimId })
    }

    /// Loads the photo if one was saved. Checks Documents first (user photos),
    /// then falls back to the asset catalog (seed fixtures).
    private var photo: UIImage? {
        guard case .photo(let filename) = completed.media else { return nil }
        return loadWhimImage(filename: filename)
    }

    private var topRot: Double          { stableRotation(from: completed.id, salt: 0, range: -3.0...3.0) }
    private var photoRot: Double        { stableRotation(from: completed.id, salt: 1, range: -4.0...4.0) }
    private var bottomRot: Double       { stableRotation(from: completed.id, salt: 2, range: -2.0...2.0) }
    private var illustrationRot: Double { stableRotation(from: completed.id, salt: 3, range: -3.0...3.0) }

    private static let paperColor = Color.whimPaper

    var body: some View {
        VStack(spacing: 16) {
            // Scrapbook stack
            VStack(spacing: -20) {
                topPaperView
                    .rotationEffect(.degrees(topRot))
                    .zIndex(2)

                if let img = photo {
                    polaroidView(image: img)
                        .rotationEffect(.degrees(photoRot))
                        .zIndex(0)
                } else if let w = whim {
                    illustrationView(whim: w)
                        .rotationEffect(.degrees(illustrationRot))
                        .zIndex(0)
                }

                bottomPaperView
                    .rotationEffect(.degrees(bottomRot))
                    .zIndex(1)
            }

            Text(formattedDate(completed.date))
                .font(.instrumentSerif(17))
                .foregroundStyle(dateTextColor)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    // MARK: - Scrapbook Elements

    @ViewBuilder
    private var topPaperView: some View {
        Text(whim?.text ?? "A whim")
            .font(.instrumentSerif(25))
            .foregroundStyle(Color.whimNearBlack)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.top, 24)
            .padding(.bottom, tearDepth + 20)
            .background(TornBottomPaper().fill(Self.paperColor))
            .overlay(TornBottomPaper().stroke(Color.black.opacity(0.07), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.13), radius: 8, x: 0, y: 4)
    }

    private func polaroidView(image: UIImage) -> some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: 220, height: 220)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 2))
            .padding(.top, 12)
            .padding(.horizontal, 12)
            .padding(.bottom, 32)
            .background(
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 2, y: 4)
            )
    }

    /// Character illustration shown when no photo exists. No polaroid border.
    private func illustrationView(whim: Whim) -> some View {
        Image(whim.illustration)
            .resizable()
            .scaledToFit()
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, minHeight: 280, maxHeight: 280)
    }

    @ViewBuilder
    private var bottomPaperView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: tearDepth + 14)

            if let feeling = completed.feeling {
                VStack(alignment: .leading, spacing: 2) {
                    Text("It made me feel")
                        .font(.instrumentSerifItalic(14))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.5))

                    // Emoji omitted — known iOS 26.3 simulator rendering bug
                    Text(feeling.cardLabel)
                        .font(.instrumentSerif(27))
                        .foregroundStyle(Color.whimNearBlack)
                }
                .padding(.bottom, 12)
            } else if let reactionEmoji = completed.reactionEmoji {
                VStack(alignment: .leading, spacing: 2) {
                    Text("My reaction")
                        .font(.instrumentSerifItalic(14))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.5))

                    Text(reactionEmoji)
                        .font(.system(size: 36))
                        .foregroundStyle(Color.whimNearBlack)
                }
                .padding(.bottom, 12)
            }

            if let note = completed.note, !note.isEmpty {
                Text(note)
                    .font(.instrumentSerif(17))
                    .foregroundStyle(Color.whimNearBlack.opacity(0.75))
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer().frame(height: 22)
        }
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TornTopPaper().fill(Self.paperColor))
        .overlay(TornTopPaper().stroke(Color.black.opacity(0.07), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.13), radius: 8, x: 0, y: 4)
    }

    // MARK: - Helpers

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: date)
    }
}

// MARK: - Preview

#Preview("With Photo") {
    let photoFilename = "whim_preview_photo.jpg"
    let docURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let imgURL = docURL.appendingPathComponent(photoFilename)
    if !FileManager.default.fileExists(atPath: imgURL.path) {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 300))
        let img = renderer.image { ctx in
            let colors = [UIColor.systemTeal.cgColor, UIColor.systemIndigo.cgColor] as CFArray
            let space = CGColorSpaceCreateDeviceRGB()
            if let gradient = CGGradient(colorsSpace: space, colors: colors, locations: nil) {
                ctx.cgContext.drawLinearGradient(gradient, start: .zero,
                                                end: CGPoint(x: 400, y: 300), options: [])
            }
        }
        try? img.jpegData(compressionQuality: 0.85)?.write(to: imgURL)
    }
    let whim = CompletedWhim(
        id: UUID(uuidString: "A1B2C3D4-E5F6-7890-ABCD-EF1234567890")!,
        whimId: WhimProvider.allWhims.first?.id ?? "",
        date: Date(), feeling: .good,
        note: "I hit up my boy Tyson and we got some chai. Def gonna try and stay in touch.",
        media: .photo(filename: photoFilename)
    )
    return WhimCard(completed: whim)
        .frame(width: 355, height: 680)
        .background(Color.whimBlueBg)
}

#Preview("No Photo — Illustration") {
    let whim = CompletedWhim(
        id: UUID(uuidString: "B2C3D4E5-F6A7-8901-BCDE-F12345678901")!,
        whimId: WhimProvider.allWhims.first?.id ?? "",
        date: Date(), feeling: .grateful,
        note: "Picked up a little bouquet from the farmers market and dropped it off at Maya's door.",
        media: nil
    )
    return WhimCard(completed: whim)
        .frame(width: 355, height: 680)
        .background(Color.whimBlueBg)
}
