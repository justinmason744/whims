import SwiftUI

struct TimelineCell: View {
    let completed: CompletedWhim
    var isHighlighted: Bool = false

    private var whim: Whim? {
        WhimProvider.allWhims.first(where: { $0.id == completed.whimId })
    }

    private var photo: UIImage? {
        guard case .photo(let filename) = completed.media else { return nil }
        return loadWhimImage(filename: filename)
    }

    private var cardRotation: Double {
        stableRotation(from: completed.id, salt: 4, range: -1.5...1.5)
    }

    var body: some View {
        HStack(spacing: 12) {
            mediaView

            VStack(alignment: .leading, spacing: 6) {
                Text(whim?.text ?? "Whim")
                    .font(.instrumentSerif(20))
                    .foregroundStyle(Color.whimNearBlack)
                    .fixedSize(horizontal: false, vertical: true)

                if let feeling = completed.feeling {
                    Text(feeling.cardLabel)
                        .font(.instrumentSerifItalic(14))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.65))
                        .lineLimit(1)
                } else if let reactionEmoji = completed.reactionEmoji {
                    Text("Reaction \(reactionEmoji)")
                        .font(.instrumentSerifItalic(14))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.65))
                        .lineLimit(1)
                }

                if let note = completed.note, !note.isEmpty {
                    Text(note)
                        .instrumentSansFont(13)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.62))
                        .lineLimit(2)
                }

                Text(dateText)
                    .instrumentSansFont(12)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.45))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.whimNearBlack.opacity(0.28))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.whimGreen.opacity(isHighlighted ? 0.45 : 0), lineWidth: 1.5)
        )
        .shadow(color: Color.whimGreen.opacity(isHighlighted ? 0.16 : 0), radius: 10, y: 3)
        .scaleEffect(isHighlighted ? 1.01 : 1.0)
        .animation(.easeOut(duration: 0.28), value: isHighlighted)
        .rotationEffect(.degrees(cardRotation))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    @ViewBuilder
    private var mediaView: some View {
        if let photo {
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        } else if let whim {
            Image(whim.illustration)
                .resizable()
                .scaledToFit()
                .frame(width: 72, height: 72)
        } else {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.whimNearBlack.opacity(0.08))
                .frame(width: 72, height: 72)
        }
    }

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: completed.date)
    }

    private var accessibilitySummary: String {
        var parts: [String] = [whim?.text ?? "Whim", "Completed \(dateText)"]
        if let note = completed.note, !note.isEmpty {
            parts.append("Note available")
        }
        return parts.joined(separator: ". ")
    }
}

#Preview {
    TimelineCell(
        completed: CompletedWhim(
            id: UUID(),
            whimId: WhimProvider.allWhims.first?.id ?? "",
            date: .now,
            feeling: .great,
            note: "Bumped into a friend and grabbed coffee.",
            media: nil
        )
    )
    .padding()
    .background(Color.whimBlueBg)
}
