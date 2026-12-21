import SwiftUI
import WhimsCore
import WhimsUI

/// What a calendar day shows: a photo, the day's character on paint, or just the date.
struct CalendarMark: Hashable {
    let photo: ImageRef?
    let kind: Kind
    let feeling: FeelingPreset?
}

/// A month of days. Done days show their photo or character; tapping one opens it.
struct MonthCalendar: View {
    @Binding var month: WhimDay
    let today: WhimDay
    let marks: [WhimDay: CalendarMark]
    /// The day's whim kind, for a faint outline on days that were missed. Nil draws nothing.
    var missedKind: ((WhimDay) -> Kind?)?
    let onOpen: (WhimDay) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            HStack {
                Text(month.monthTitle)
                    .whimsType(.title2)
                Spacer()
                GlassEffectContainer {
                    HStack(spacing: Spacing.xSmall) {
                        Button("Previous month", systemImage: "chevron.left") { shift(-1) }
                            .labelStyle(.iconOnly)
                            .frame(width: 36, height: 36)
                            .glassEffect(.regular.interactive(), in: .circle)
                        Button("Next month", systemImage: "chevron.right") { shift(1) }
                            .labelStyle(.iconOnly)
                            .frame(width: 36, height: 36)
                            .glassEffect(.regular.interactive(), in: .circle)
                            .disabled(month.firstOfMonth >= today.firstOfMonth)
                            .opacity(month.firstOfMonth >= today.firstOfMonth ? 0.35 : 1)
                    }
                }
            }
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(Array(["S", "M", "T", "W", "T", "F", "S"].enumerated()), id: \.offset) { _, letter in
                    Text(letter)
                        .whimsType(.caption)
                        .foregroundStyle(Palette.inkSecondary)
                        .frame(height: 22)
                }
            }
            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(-(month.firstOfMonth.weekday - 1) ..< 0, id: \.self) { _ in
                    Color.clear.frame(height: 56)
                }
                ForEach(1 ... month.daysInMonth, id: \.self) { number in
                    let day = WhimDay(year: month.year, month: month.month, day: number)!
                    DayCell(
                        number: number, isToday: day == today, isFuture: day > today, mark: marks[day],
                        missed: day < today && marks[day] == nil ? missedKind?(day) : nil
                    ) {
                        onOpen(day)
                    }
                }
            }
        }
        .foregroundStyle(Palette.ink)
        .sensoryFeedback(.selection, trigger: month)
    }

    private func shift(_ months: Int) {
        withAnimation(.easeInOut(duration: 0.25)) { month = month.addingMonths(months) }
    }
}

private struct DayCell: View {
    let number: Int
    let isToday: Bool
    let isFuture: Bool
    let mark: CalendarMark?
    /// The whim's kind on a past day with nothing done: drawn as a faint grey outline.
    let missed: Kind?
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 3) {
            Group {
                if let mark {
                    Button(action: onTap) {
                        if let photo = mark.photo {
                            RefImage(ref: photo)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        } else {
                            CharacterView(kind: mark.kind, mood: .done, feeling: mark.feeling, boils: false)
                                .padding(-3)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Open day \(number)")
                } else if let missed {
                    Button(action: onTap) {
                        CharacterView(kind: missed, mood: .waiting, boils: false, grey: true, painted: false)
                            .padding(3)
                            .opacity(0.45)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Day \(number), missed. Open it")
                } else {
                    Color.clear
                }
            }
            .frame(width: 38, height: 38)
            Text("\(number)")
                .whimsType(.caption)
                .fontWeight(isToday ? .medium : .regular)
                // Only days with a whim done get dark numbers; missed and future days are the same grey.
                .foregroundStyle(mark != nil || isToday ? Palette.ink : Palette.ink.opacity(0.32))
                .overlay(alignment: .bottom) {
                    if isToday {
                        Capsule().fill(Palette.ink).frame(width: 12, height: 2).offset(y: 4)
                    }
                }
        }
        .frame(height: 56)
    }
}
