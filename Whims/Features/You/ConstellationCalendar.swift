import SwiftUI
import WhimsCore
import WhimsUI

/// One month: each done day is its character over its number. Missed days are a quiet dot and
/// their number stays grey, like days still to come. Tapping a done or missed day opens it.
struct MonthGrid: View {
    let month: WhimDay
    var showWeekdays = false
    let today: WhimDay
    let marks: [WhimDay: CalendarMark]
    /// The first day you could have done a whim; missed dots start here.
    let firstDay: WhimDay
    let onOpen: (WhimDay) -> Void

    private let cell: CGFloat = 46
    private let rowGap: CGFloat = 18

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text(title).whimsType(.title2)
            if showWeekdays { weekdays }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: rowGap) {
                ForEach(0 ..< leading, id: \.self) { _ in Color.clear.frame(height: cell + 20) }
                ForEach(days, id: \.self) { day in dayCell(day) }
            }
        }
    }

    private var title: String {
        month.year == today.year ? month.date.formatted(.dateTime.month(.wide)) : month.date.formatted(.dateTime.month(.wide).year())
    }

    private var days: [WhimDay] {
        (0 ..< month.daysInMonth).map { month.firstOfMonth.advanced(by: $0) }
    }

    private var leading: Int { month.firstOfMonth.weekday - 1 }

    private var weekdays: some View {
        HStack(spacing: 0) {
            ForEach(Array(Calendar.current.veryShortStandaloneWeekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .whimsType(.caption)
                    .foregroundStyle(Palette.ink.opacity(0.4))
                    .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }

    private func dayCell(_ day: WhimDay) -> some View {
        let mark = marks[day]
        let missed = mark == nil && day >= firstDay && day < today
        return VStack(spacing: 4) {
            ZStack {
                if let mark {
                    CharacterView(spec: CharacterSpec(kind: mark.kind, feeling: mark.feeling), boils: false)
                } else if missed {
                    Circle().fill(Palette.ink.opacity(0.18)).frame(width: 5, height: 5)
                }
            }
            .frame(width: cell, height: cell)
            Text("\(day.day)")
                .whimsType(.caption)
                .foregroundStyle(Palette.ink.opacity(mark != nil ? 1 : 0.3))
                .overlay(alignment: .bottom) {
                    if day == today {
                        Capsule().fill(Palette.ink).frame(width: 14, height: 2).offset(y: 4)
                    }
                }
        }
        .contentShape(Rectangle())
        .onTapGesture { if mark != nil || missed { onOpen(day) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.date.formatted(.dateTime.month(.wide).day()) + (mark != nil ? ", done" : missed ? ", missed" : ""))
        .accessibilityAddTraits(mark != nil || missed ? .isButton : [])
    }
}
