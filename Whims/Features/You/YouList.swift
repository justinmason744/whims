import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// Every done day, oldest first and opening on the newest, as a loose scrapbook: photos alternate size, the character sits
/// on the photo's corner, and the line underneath. Days without a note are a single quiet row.
struct YouList: View {
    struct Entry: Identifiable {
        let record: DayRecord
        let whim: Whim
        var id: WhimDay { record.day }
    }

    let entries: [Entry]
    var nextUnlock: Date?
    let onOpen: (WhimDay) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Spacing.xLarge) {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    Button { onOpen(entry.record.day) } label: {
                        row(entry, index: index)
                    }
                    .buttonStyle(.plain)
                }
                tomorrow
            }
            // A faint thread down the date column ties the days together and runs on into tomorrow.
            .background(alignment: .topLeading) {
                Rectangle()
                    .fill(Palette.ink.opacity(0.08))
                    .frame(width: 1)
                    .padding(.leading, 20)
                    .padding(.top, 52)
                    .padding(.bottom, 20)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Spacing.xLarge)
            .padding(.top, Spacing.large)
            .padding(.bottom, 140)
        }
        .defaultScrollAnchor(.bottom)
    }

    /// The lead-in at the end: tomorrow, still in pencil, with when it opens.
    private var tomorrow: some View {
        HStack(alignment: .center, spacing: 14) {
            Circle()
                .fill(Palette.ink.opacity(0.18))
                .frame(width: 7, height: 7)
                .frame(width: 40)
            CharacterView(kind: .wander, mood: .waiting, boils: false, grey: true, painted: false)
                .frame(width: 52, height: 52)
                .opacity(0.5)
            VStack(alignment: .leading, spacing: 2) {
                Text("Tomorrow").font(FeedType.line).foregroundStyle(Palette.ink.opacity(0.5))
                if let nextUnlock {
                    Text("Opens \(nextUnlock.formatted(.dateTime.hour().minute()))")
                        .font(FeedType.meta())
                        .foregroundStyle(Palette.ink.opacity(0.4))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, Spacing.large)
        .accessibilityElement(children: .combine)
    }

    private func row(_ entry: Entry, index: Int) -> some View {
        let note = entry.record.note
        return HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Text("\(entry.record.day.day)").whimsType(.title2)
                    .padding(.horizontal, 4)
                    .background(Color(white: 0.975))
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
                    Text(line).font(FeedType.line).multilineTextAlignment(.leading)
                } else {
                    Text("You \(entry.whim.done)").font(FeedType.line).foregroundStyle(Palette.ink.opacity(0.6))
                }
                if let feeling = note?.feeling {
                    FeelingTag(feeling: feeling, kind: entry.whim.kind)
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
