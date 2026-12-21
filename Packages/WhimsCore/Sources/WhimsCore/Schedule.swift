import Foundation

/// Gives everyone the same whims for any whim day, from an ordered list that cycles.
///
/// The list is validated on load: it is not empty, ids are unique, and no kind
/// appears on two consecutive days, including where the list wraps around.
public struct Schedule: Sendable {
    public enum Invalid: Error, Equatable, Sendable {
        case unreadable
        case empty
        case duplicateID(Whim.ID)
        case sameKindTwiceInARow(dayIndex: Int)
    }

    private let startsOn: WhimDay
    private let days: [Entry]
    private let byID: [Whim.ID: Whim]

    /// The list that ships in the app. Validity is guaranteed by the package tests.
    public static let bundled: Schedule = {
        guard let url = Bundle.module.url(forResource: "whims", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let schedule = try? Schedule(data: data) else {
            preconditionFailure("Bundled whims.json is missing or invalid")
        }
        return schedule
    }()

    /// Loads a schedule from JSON: `{"startsOn": "yyyy-MM-dd", "days": [{"kind", "main", "other"}]}`.
    public init(data: Data) throws(Invalid) {
        let file: File
        do { file = try JSONDecoder().decode(File.self, from: data) } catch { throw .unreadable }
        guard !file.days.isEmpty else { throw .empty }

        var byID: [Whim.ID: Whim] = [:]
        let entries = file.days.map(Entry.init)
        for entry in entries {
            for whim in [entry.main, entry.other] {
                guard byID.updateValue(whim, forKey: whim.id) == nil else { throw .duplicateID(whim.id) }
            }
        }
        if entries.count > 1 {
            for index in entries.indices where entries[index].kind == entries[(index + 1) % entries.count].kind {
                throw .sameKindTwiceInARow(dayIndex: index)
            }
        }
        startsOn = file.startsOn
        days = entries
        self.byID = byID
    }

    public func dailyWhims(for day: WhimDay) -> DailyWhims {
        let offset = startsOn.distance(to: day)
        let index = ((offset % days.count) + days.count) % days.count
        let entry = days[index]
        return DailyWhims(day: day, main: entry.main, other: entry.other)
    }

    public func whim(id: Whim.ID) -> Whim? { byID[id] }

    /// Every whim in schedule order, main before other.
    public var allWhims: [Whim] { days.flatMap { [$0.main, $0.other] } }
}

private extension Schedule {
    struct Entry: Sendable {
        let kind: Kind
        let main: Whim
        let other: Whim

        init(_ day: File.Day) {
            kind = day.kind
            main = Whim(id: day.main.id, text: day.main.text, kind: day.kind, linePrompt: day.main.linePrompt, done: day.main.done ?? "")
            other = Whim(
                id: day.other.id,
                text: day.other.text,
                kind: day.other.kind ?? day.kind,
                linePrompt: day.other.linePrompt,
                done: day.other.done ?? ""
            )
        }
    }

    struct File: Decodable {
        struct Item: Decodable {
            let id: Whim.ID
            let text: String
            let linePrompt: String
            let done: String?
            /// The other whim's own character; the day's kind when missing.
            let kind: Kind?
        }

        struct Day: Decodable {
            let kind: Kind
            let main: Item
            let other: Item
        }

        let startsOn: WhimDay
        let days: [Day]
    }
}
