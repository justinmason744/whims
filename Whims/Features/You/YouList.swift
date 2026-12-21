import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// Every done day, newest first, as a loose scrapbook: photos alternate size, the character sits
/// on the photo's corner, and the line underneath. Days without a note are a single quiet row.
struct YouList: View {
    struct Entry: Identifiable {
        let record: DayRecord
        let whim: Whim
        var id: WhimDay { record.day }
    }

    let entries: [Entry]
    let onOpen: (WhimDay) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: Spacing.large) {
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                Button { onOpen(entry.record.day) } label: {
                    row(entry, index: index)
                }
                .buttonStyle(.plain)
                .popIn(index)
            }
        }
    }

    private func row(_ entry: Entry, index: Int) -> some View {
        let note = entry.record.note
        return HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Text("\(entry.record.day.day)").whimsType(.title2)
                Text(entry.record.day.date.formatted(.dateTime.month(.abbreviated)))
                    .whimsType(.caption)
                    .foregroundStyle(Palette.ink.opacity(0.5))
            }
            .frame(width: 40)
            VStack(alignment: .leading, spacing: 8) {
                if let photo = note?.photo {
                    let side: CGFloat = index.isMultiple(of: 2) ? 224 : 176
                    RefImage(ref: photo)
                        .frame(width: side, height: side)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.medium, style: .continuous))
                        .overlay(alignment: .bottomTrailing) {
                            character(entry).frame(width: 60, height: 60).offset(x: 26, y: 16)
                        }
                        .padding(.bottom, 6)
                } else {
                    character(entry).frame(width: 64, height: 64).offset(x: -8)
                }
                if let line = note?.line, !line.isEmpty {
                    Text(line).whimsType(.bodyLarge).multilineTextAlignment(.leading)
                } else {
                    Text("You \(entry.whim.done)").whimsType(.bodyLarge).foregroundStyle(Palette.ink.opacity(0.6))
                }
                if let feeling = note?.feeling {
                    Text("Feeling \(feeling.name)")
                        .whimsType(.caption)
                        .foregroundStyle(Palette.paint(for: feeling).deep)
                }
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder private func character(_ entry: Entry) -> some View {
        if let feeling = entry.record.note?.feeling {
            CharacterView(kind: entry.whim.kind, mood: .done, wearing: feeling, boils: false)
        } else {
            CharacterView(kind: entry.whim.kind, mood: .done, boils: false)
        }
    }
}
