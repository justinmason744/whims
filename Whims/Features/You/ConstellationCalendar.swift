import SwiftUI
import WhimsCore
import WhimsUI

/// A month as a constellation: each done day is its character, and days in a row are joined by a
/// line of light that runs into the characters' own outlines, which light up gold. Missed days are
/// a quiet dot. Tapping a done or missed day opens it.
struct ConstellationCalendar: View {
    /// How a run carries on from Saturday to the next Sunday, a row down.
    enum Wrap: String {
        /// The light runs out past Saturday and fades, then fades back in before Sunday.
        case fade
        /// The light swoops down between the rows, from Saturday back to Sunday.
        case swoop

        static var current: Wrap {
            UserDefaults.standard.string(forKey: "whims.wrapStyle").flatMap(Wrap.init(rawValue:)) ?? .fade
        }
    }

    private struct Link {
        let points: [CGPoint]
        /// Which end fades away, for a run that carries on to the next row.
        var fades: Edge?
    }

    let month: WhimDay
    var showWeekdays = false
    var wrap: Wrap = .current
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
            Text(title).whimsType(.title2)
            if showWeekdays { weekdays }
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
        }
    }

    private var title: String {
        month.year == today.year ? month.date.formatted(.dateTime.month(.wide)) : month.date.formatted(.dateTime.month(.wide).year())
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

    /// Done days in a row, including across a weekend into the next week's row.
    private var runs: [[WhimDay]] {
        var result: [[WhimDay]] = []
        var current: [WhimDay] = []
        for day in days {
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

    /// Every link between neighbors in a run: from the right edge of one character to the left edge of
    /// the next. A run that wraps from Saturday to Sunday either fades out and back in, or swoops.
    private func links(column: CGFloat, width: CGFloat) -> [Link] {
        let reach = cell * 0.62 * 0.5
        return runs.flatMap { run in
            zip(run, run.dropFirst()).flatMap { left, right -> [Link] in
                let start = center(of: left, column: column)
                let end = center(of: right, column: column)
                let from = CGPoint(x: start.x + reach, y: start.y + 1)
                let to = CGPoint(x: end.x - reach, y: end.y + 1)
                guard start.y != end.y else { return [Link(points: arc(from, to, lift: 2.5))] }
                switch wrap {
                case .fade:
                    let outEnd = CGPoint(x: min(width + 6, from.x + column * 0.75), y: from.y - 3)
                    let inStart = CGPoint(x: max(-6, to.x - column * 0.75), y: to.y - 3)
                    return [
                        Link(points: arc(from, outEnd, lift: 1.5), fades: .trailing),
                        Link(points: arc(inStart, to, lift: 1.5), fades: .leading)
                    ]
                case .swoop:
                    // Down past Saturday's number, back along the gap between rows, then up into Sunday.
                    let gapY = start.y + cell / 2 + numberGap + 16 + rowGap / 2
                    return [Link(points: [
                        from,
                        CGPoint(x: from.x + 10, y: from.y + 14),
                        CGPoint(x: from.x + 2, y: gapY - 4),
                        CGPoint(x: from.x - column * 0.6, y: gapY),
                        CGPoint(x: (from.x + to.x) / 2, y: gapY + 3),
                        CGPoint(x: to.x + column * 0.6, y: gapY),
                        CGPoint(x: to.x - 2, y: gapY + 6),
                        CGPoint(x: to.x - 10, y: to.y - 12),
                        to
                    ])]
                }
            }
        }
    }

    private func arc(_ from: CGPoint, _ to: CGPoint, lift: CGFloat) -> [CGPoint] {
        let middle = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2 - lift)
        return [
            from,
            CGPoint(x: (from.x + middle.x) / 2, y: (from.y + middle.y) / 2 - lift * 0.25),
            middle,
            CGPoint(x: (middle.x + to.x) / 2, y: (middle.y + to.y) / 2 - lift * 0.25),
            to
        ]
    }

    private func light(column: CGFloat, size: CGSize) -> some View {
        let paths = links(column: column, width: size.width)
        let shape = ZStack {
            ForEach(Array(paths.enumerated()), id: \.offset) { index, link in
                InkStroke(link.points, width: 2.6, seed: index * 13 + 5, color: .white)
                    .mask {
                        if let edge = link.fades {
                            fadeMask(edge, points: link.points)
                        } else {
                            Color.white
                        }
                    }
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

    /// Fades a stub toward its open end.
    private func fadeMask(_ edge: Edge, points: [CGPoint]) -> some View {
        let xs = points.map(\.x)
        return GeometryReader { proxy in
            let lo = (xs.min() ?? 0) / max(1, proxy.size.width)
            let hi = (xs.max() ?? 0) / max(1, proxy.size.width)
            LinearGradient(
                stops: edge == .trailing
                    ? [.init(color: .white, location: lo + (hi - lo) * 0.25), .init(color: .clear, location: hi)]
                    : [.init(color: .clear, location: lo), .init(color: .white, location: lo + (hi - lo) * 0.75)],
                startPoint: .leading, endPoint: .trailing
            )
        }
    }

    private func sparkles(column: CGFloat) -> some View {
        let points = links(column: column, width: column * 7).enumerated().flatMap { index, link -> [(CGPoint, CGFloat, Double)] in
            let middle = link.points[link.points.count / 2]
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
