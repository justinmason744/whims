#if DEBUG
import SwiftUI
import WhimsCore
import WhimsUI

// MARK: - A. Constellation: done days joined by an ink line, runs read as shapes

struct YouConstellation: View {
    private let cell: CGFloat = 52
    private let rowGap: CGFloat = 30

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.large) {
            YouHeader()
            VStack(alignment: .leading, spacing: 4) {
                Text("12 whims in December").whimsType(.title2)
                Text("Your longest run was four days, the 14th to the 17th.")
                    .whimsType(.bodyMedium)
                    .foregroundStyle(Palette.ink.opacity(0.6))
            }
            GeometryReader { proxy in
                let column = proxy.size.width / 7
                ZStack(alignment: .topLeading) {
                    ForEach(runs, id: \.self) { run in
                        InkPath(
                            run.map { point(for: $0, column: column, width: proxy.size.width) },
                            width: 2.2,
                            color: Palette.ink.opacity(0.55)
                        )
                    }
                    ForEach(DemoMonth.days) { day in
                        let center = position(of: day.id, column: column)
                        Group {
                            if day.done {
                                CharacterView(kind: day.kind, mood: .done, feeling: day.feeling, boils: false)
                                    .frame(width: cell, height: cell)
                            } else if day.id < DemoMonth.today {
                                Circle().fill(Palette.ink.opacity(0.18)).frame(width: 5, height: 5)
                            } else {
                                Text("\(day.id)").whimsType(.caption).foregroundStyle(Palette.ink.opacity(0.28))
                            }
                        }
                        .position(center)
                    }
                }
            }
            .frame(height: CGFloat(rows) * (cell + rowGap))
            HStack(spacing: Spacing.large) {
                legend(dot: false, "Did it")
                legend(dot: true, "Missed")
            }
        }
        .padding(.top, Spacing.small)
    }

    private var rows: Int { (DemoMonth.leading + 31 + 6) / 7 }

    private func position(of day: Int, column: CGFloat) -> CGPoint {
        let index = day - 1 + DemoMonth.leading
        return CGPoint(x: column * (CGFloat(index % 7) + 0.5), y: CGFloat(index / 7) * (cell + rowGap) + cell / 2)
    }

    private func point(for day: Int, column: CGFloat, width: CGFloat) -> UnitPoint {
        let center = position(of: day, column: column)
        return UnitPoint(x: center.x / width, y: center.y / (CGFloat(rows) * (cell + rowGap)))
    }

    /// Consecutive done days, as chains of two or more.
    private var runs: [[Int]] {
        var result: [[Int]] = []
        var current: [Int] = []
        for day in DemoMonth.days {
            let weekStart = (day.id - 1 + DemoMonth.leading) % 7 == 0
            if weekStart, current.count > 1 { result.append(current) }
            if weekStart { current = [] }
            if day.done { current.append(day.id) } else {
                if current.count > 1 { result.append(current) }
                current = []
            }
        }
        if current.count > 1 { result.append(current) }
        return result
    }

    private func legend(dot: Bool, _ text: String) -> some View {
        HStack(spacing: 6) {
            if dot {
                Circle().fill(Palette.ink.opacity(0.18)).frame(width: 5, height: 5)
            } else {
                CharacterView(kind: .sayIt, mood: .done, boils: false).frame(width: 22, height: 22)
            }
            Text(text).whimsType(.caption).foregroundStyle(Palette.ink.opacity(0.6))
        }
    }
}

// MARK: - B. Group portrait: the month's characters standing together, then the calendar

struct YouPortrait: View {
    /// Hand-placed so the crowd reads as a group photo: back row small, front row big.
    private static let slots: [(x: CGFloat, y: CGFloat, size: CGFloat)] = [
        (0.14, 0.30, 62), (0.32, 0.22, 58), (0.50, 0.18, 66), (0.68, 0.24, 58), (0.86, 0.30, 62),
        (0.06, 0.62, 74), (0.24, 0.56, 80), (0.43, 0.52, 86), (0.62, 0.55, 80), (0.80, 0.58, 76),
        (0.34, 0.86, 96), (0.62, 0.86, 92)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.large) {
            YouHeader()
            VStack(alignment: .leading, spacing: 6) {
                Text("December so far").whimsType(.title2)
                Text("12 whims, mostly giddy.")
                    .whimsType(.bodyMedium)
                    .foregroundStyle(Palette.ink.opacity(0.6))
            }
            GeometryReader { proxy in
                ZStack {
                    ForEach(Array(DemoMonth.doneDays.enumerated()), id: \.offset) { index, day in
                        let slot = Self.slots[index % Self.slots.count]
                        CharacterView(kind: day.kind, mood: .done, feeling: day.feeling, boils: index % 3 == 0)
                            .frame(width: slot.size, height: slot.size)
                            .position(x: proxy.size.width * slot.x, y: proxy.size.height * slot.y)
                    }
                }
            }
            .frame(height: 280)
            WeekStrip()
        }
        .padding(.top, Spacing.small)
    }
}

/// The calendar, compact: one row per week, a dot for done and nothing for missed.
struct WeekStrip: View {
    var body: some View {
        VStack(spacing: 10) {
            ForEach(0 ..< 5, id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(0 ..< 7, id: \.self) { weekday in
                        let day = week * 7 + weekday + 1 - DemoMonth.leading
                        VStack(spacing: 3) {
                            if day >= 1, day <= 31 {
                                let done = DemoMonth.days[day - 1].done
                                Text("\(day)")
                                    .whimsType(.caption)
                                    .foregroundStyle(Palette.ink.opacity(done || day == DemoMonth.today ? 1 : 0.3))
                                Circle()
                                    .fill(done ? Palette.ramp(for: DemoMonth.days[day - 1].kind).strong : .clear)
                                    .frame(width: 5, height: 5)
                            } else {
                                Color.clear.frame(height: 20)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
}

// MARK: - C. Scrapbook: your notes as a loose collage, newest first

struct YouScrapbook: View {
    private struct Piece: Identifiable {
        let id: Int
        let photo: String?
        let kind: Kind
        let feeling: FeelingPreset?
        let line: String
    }

    private let pieces: [Piece] = [
        Piece(id: 20, photo: "n_sunset", kind: .reachOut, feeling: .brave, line: "Called my grandma on the walk home."),
        Piece(id: 17, photo: "n_books", kind: .share, feeling: .proud, line: "Left my favorite book on the office shelf."),
        Piece(id: 16, photo: nil, kind: .stranger, feeling: .giddy, line: "Told the bus driver to have a good one. He laughed."),
        Piece(id: 14, photo: "n_flowers", kind: .sayIt, feeling: .giddy, line: "Flowers for the front desk."),
        Piece(id: 9, photo: "n_coffee", kind: .wander, feeling: .proud, line: "Bought the next coffee.")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.large) {
            YouHeader()
            Text("December").whimsType(.title2)
            ForEach(Array(pieces.enumerated()), id: \.offset) { index, piece in
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 2) {
                        Text("\(piece.id)").whimsType(.title2)
                        Text("Dec").whimsType(.caption).foregroundStyle(Palette.ink.opacity(0.5))
                    }
                    .frame(width: 40)
                    VStack(alignment: .leading, spacing: 8) {
                        if let photo = piece.photo {
                            Image(photo)
                                .resizable()
                                .scaledToFill()
                                .frame(width: index.isMultiple(of: 2) ? 230 : 180, height: index.isMultiple(of: 2) ? 230 : 180)
                                .clipShape(RoundedRectangle(cornerRadius: Radius.medium, style: .continuous))
                                .overlay(alignment: .bottomTrailing) {
                                    CharacterView(kind: piece.kind, mood: .done, feeling: piece.feeling, boils: false)
                                        .frame(width: 64, height: 64)
                                        .offset(x: 28, y: 18)
                                }
                        } else {
                            CharacterView(kind: piece.kind, mood: .done, feeling: piece.feeling, boils: false)
                                .frame(width: 72, height: 72)
                        }
                        Text(piece.line).whimsType(.bodyLarge)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.top, Spacing.small)
    }
}

// MARK: - D. Ribbon: calendar, then how the month felt as one long watercolor wash

struct YouRibbon: View {
    private let feelings: [(FeelingPreset, Int)] = [(.giddy, 3), (.proud, 2), (.relieved, 2), (.brave, 2), (.lucky, 1)]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xLarge) {
            YouHeader()
            VStack(alignment: .leading, spacing: Spacing.medium) {
                Text("December").whimsType(.title2)
                WeekStrip()
            }
            VStack(alignment: .leading, spacing: Spacing.medium) {
                Text("How December felt").whimsType(.title2)
                GeometryReader { proxy in
                    let total = CGFloat(feelings.map(\.1).reduce(0, +))
                    let usable = proxy.size.width - 10
                    HStack(spacing: -10) {
                        ForEach(Array(feelings.enumerated()), id: \.offset) { index, item in
                            PaintPool(Palette.ramp(for: item.0))
                                .frame(width: usable * CGFloat(item.1) / total + 10, height: 64)
                                .overlay {
                                    CharacterView(kind: Kind.allCases[index], mood: .done, feeling: item.0, painted: false)
                                        .frame(width: 58, height: 58)
                                }
                        }
                    }
                }
                .frame(height: 64)
                HStack(spacing: 0) {
                    ForEach(feelings, id: \.0) { feeling, count in
                        VStack(spacing: 1) {
                            Text(feeling.rawValue.capitalized).whimsType(.caption)
                            Text("\(count)").whimsType(.caption).foregroundStyle(Palette.ink.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding(.top, Spacing.small)
    }
}
#endif
