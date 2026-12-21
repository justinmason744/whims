import SwiftUI
import WhimsCore
import WhimsUI

// MARK: Sheets

enum InfoTopic: String, Identifiable {
    case people, you, variety, together

    var id: String { rawValue }

    init?(step: Int) {
        switch step {
        case 0: self = .variety
        case 1: self = .people
        case 2: self = .you
        case 3: self = .together
        default: return nil
        }
    }

    var title: String {
        switch self {
        case .people: "A note means more than you think."
        case .you: "Kindness lifts the giver too."
        case .variety: "Variety keeps it working."
        case .together: "Everyone gets the same whim."
        }
    }

    var body: String {
        switch self {
        case .people:
            "Researchers at the University of Pittsburgh had people send a quick \"thinking of you\" note. "
                + "Senders guessed it would barely matter. The people who got one were much happier than senders expected. "
                + "A University of Chicago study found the same for thank-you notes."
        case .you:
            "A University of Oxford review of 27 studies found that small kind acts lift your own mood, not just the other person's."
        case .variety:
            "Researchers at the University of California, Riverside found that doing the same kind act every day wears off. "
                + "Mixing it up keeps the lift."
        case .together:
            "University of Chicago researchers found that talking to a stranger feels far better than people expect. "
                + "Knowing your friends are doing the same whim today makes it easier to start."
        }
    }
}

struct InfoSheet: View {
    let topic: InfoTopic

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text(topic.title).whimsType(.title2)
            Text(topic.body).whimsType(.bodyLarge)
            Text("Sources are in Settings, under References.")
                .whimsType(.caption)
                .foregroundStyle(Palette.inkSecondary)
        }
        .foregroundStyle(Palette.ink)
        .padding(Spacing.xLarge)
        .presentationDetents([.height(330)])
        .presentationDragIndicator(.visible)
    }
}

struct WidgetStepsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.large) {
            Text("Add it in three steps").whimsType(.title2)
            ForEach(Array([
                "Touch and hold an empty spot on your Home Screen.",
                "Tap Edit, then Add Widget.",
                "Search for Whims and pick a size."
            ].enumerated()), id: \.offset) { index, line in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                    Text("\(index + 1)")
                        .whimsType(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Palette.ink, in: Circle())
                    Text(line).whimsType(.bodyLarge)
                }
            }
            Button { dismiss() } label: {
                Text("Got it").whimsType(.bodyLarge).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.glassProminent)
            .foregroundStyle(.white)
            .controlSize(.large)
        }
        .foregroundStyle(Palette.ink)
        .padding(Spacing.xLarge)
        .presentationDetents([.height(360)])
        .presentationDragIndicator(.visible)
    }
}
