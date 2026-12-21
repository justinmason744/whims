import SwiftUI
import WhimsCore
import WhimsUI

/// A month as a constellation: each done day is its character, and days in a row are joined by a
/// line of light that runs into the characters' own outlines, which light up gold. Missed days are
/// a quiet dot. Tapping a done or missed day opens it.
struct ConstellationCalendar: View {
    @Binding var month: WhimDay
    let today: WhimDay
    let marks: [WhimDay: CalendarMark]
    /// The first day you could have done a whim; missed dots start here.
    let firstDay: WhimDay
    let onOpen: (WhimDay) -> Void

    private let cell: CGFloat = 50
    private let numberGap: CGFloat = 4
    private let rowGap: CGFloat = 22
    private var rowHeight: CGFloat { cell + numberGap + 16 + rowGap }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            header
            weekdays
            GeometryReader { proxy in
                let column = proxy.size.width / 7
                ZStack(alignment: .topLeading) {
                    light(column: column, size: proxy.size)
                    ForEach(Array(days.enumerated()), id: \.element) { index, day in
                        dayCell(day)
                            .frame(width: column, height: cell + numberGap + 16)
                            .position(x: center(of: day, column: column).x, y: center(of: day, column: column).y + (numberGap + 16) / 2)
                            .popIn(index, from: 0.8)
                    }
                    sparkles(column: column)
                }
            }
            .frame(height: CGFloat(rows) * rowHeight - rowGap)
            .id(month)
        }
    }

    // MARK: Layout

    private var days: [WhimDay] {
        (0 ..< month.daysInMonth).map { month.firstOfMonth.advanced(by: $0) }
    }

    private var leading: Int { month.firstOfMonth.weekday - 1 }
    private var rows: Int { (leading + month.daysInMonth + 6) / 7 }

    private func slot(of day: WhimDay) -> Int {
        leading + month.firstOfMonth.distance(to: day)
    }

    /// The center of a day's character.
    private func center(of day: WhimDay, column: CGFloat) -> CGPoint {
        let index = slot(of: day)
        return CGPoint(x: column * (CGFloat(index % 7) + 0.5), y: CGFloat(index / 7) * rowHeight + cell / 2)
    }

    /// Done days in a row, split at week ends so each chain stays on its own line.
    private var runs: [[WhimDay]] {
        var result: [[WhimDay]] = []
        var current: [WhimDay] = []
        for day in days {
            if slot(of: day) % 7 == 0 {
                if current.count > 1 { result.append(current) }
                current = []
            }
            if marks[day] != nil {
                current.append(day)
            } else {
                if current.count > 1 { result.append(current) }
                current = []
            }
        }
        if current.count > 1 { result.append(current) }
        return result
    }

    private var litDays: Set<WhimDay> { Set(runs.flatMap(\.self)) }

    // MARK: Pieces

    private var header: some View {
        HStack {
            Text(month.monthTitle).whimsType(.title2)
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
    }

    private func shift(_ months: Int) {
        month = month.addingMonths(months)
    }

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

    @ViewBuilder private func dayCell(_ day: WhimDay) -> some View {
        let mark = marks[day]
        let missed = mark == nil && day >= firstDay && day < today
        VStack(spacing: numberGap) {
            ZStack {
                if let mark {
                    let spec = CharacterSpec(kind: mark.kind, feeling: mark.feeling)
                    CharacterView(spec: spec, boils: false)
                    if litDays.contains(day) {
                        // The light runs along this character's own outline.
                        GoldLight()
                            .mask(CharacterView(spec: spec.outlineOnly(), boils: false))
                            .shadow(color: Color(red: 1, green: 0.86, blue: 0.5).opacity(0.8), radius: 4)
                            .shadow(color: Color(red: 1, green: 0.9, blue: 0.6).opacity(0.5), radius: 10)
                    }
                } else if missed {
                    Circle().fill(Palette.ink.opacity(0.2)).frame(width: 5, height: 5)
                }
            }
            .frame(width: cell, height: cell)
            Text("\(day.day)")
                .whimsType(.caption)
                .foregroundStyle(Palette.ink.opacity(mark != nil ? 1 : 0.32))
                .overlay(alignment: .bottom) {
                    if day == today {
                        Capsule().fill(Palette.ink).frame(width: 14, height: 2).offset(y: 4)
                    }
                }
        }
        .contentShape(Rectangle())
        .onTapGesture { if mark != nil || missed { onOpen(day) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel(day, done: mark != nil, missed: missed))
        .accessibilityAddTraits(mark != nil || missed ? .isButton : [])
    }

    private func accessibilityLabel(_ day: WhimDay, done: Bool, missed: Bool) -> String {
        let date = day.date.formatted(.dateTime.month(.wide).day())
        if done { return litDays.contains(day) ? "\(date), done, part of a run" : "\(date), done" }
        return missed ? "\(date), missed" : date
    }

    /// Every link between neighbors in a run: from the right edge of one character to the left edge of the next.
    private func links(column: CGFloat) -> [[CGPoint]] {
        let reach = cell * 0.62 * 0.5
        return runs.flatMap { run in
            zip(run, run.dropFirst()).map { left, right in
                let start = center(of: left, column: column)
                let end = center(of: right, column: column)
                let from = CGPoint(x: start.x + reach, y: start.y + 1)
                let to = CGPoint(x: end.x - reach, y: end.y + 1)
                let middle = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2 - 2.5)
                return [
                    from,
                    CGPoint(x: (from.x + middle.x) / 2, y: (from.y + middle.y) / 2 - 0.6),
                    middle,
                    CGPoint(x: (middle.x + to.x) / 2, y: (middle.y + to.y) / 2 - 0.6),
                    to
                ]
            }
        }
    }

    private func light(column: CGFloat, size: CGSize) -> some View {
        let paths = links(column: column)
        let shape = ZStack {
            ForEach(Array(paths.enumerated()), id: \.offset) { index, points in
                InkStroke(points, width: 2.6, seed: index * 13 + 5, color: .white)
            }
        }
        .frame(width: size.width, height: size.height)
        return ZStack {
            // A soft glow under the line, then the line itself.
            GoldLight().mask(shape).blur(radius: 5)
            GoldLight().mask(shape)
        }
        .frame(width: size.width, height: size.height)
        .popIn(min(days.count, 12), from: 1)
    }

    private func sparkles(column: CGFloat) -> some View {
        let points = links(column: column).enumerated().flatMap { index, link -> [(CGPoint, CGFloat, Double)] in
            let middle = link[2]
            return [
                (CGPoint(x: middle.x - 4, y: middle.y - 9), 9, Double(index) * 0.37),
                (CGPoint(x: middle.x + 6, y: middle.y + 8), 6, Double(index) * 0.37 + 0.5)
            ]
        }
        return ZStack(alignment: .topLeading) {
            ForEach(Array(points.enumerated()), id: \.offset) { _, item in
                Sparkle(size: item.1, phase: item.2)
                    .position(item.0)
            }
        }
        .allowsHitTesting(false)
    }
}
