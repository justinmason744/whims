import Foundation

/// The local calendar date a whim belongs to.
///
/// A whim day stays open until 4 am the next morning, so someone finishing
/// at 1 am still counts toward the day before. Everyone shares the same whim
/// for the same `WhimDay`. Codes as `yyyy-MM-dd`.
public struct WhimDay: Hashable, Comparable, Sendable {
    /// The hour at which a new whim day starts.
    public static let rolloverHour = 4

    /// Days since 1970-01-01 in the proleptic Gregorian calendar.
    let ordinal: Int

    init(ordinal: Int) { self.ordinal = ordinal }

    /// The whim day for an instant, read in `calendar`'s time zone, with the 4 am grace.
    public init(now: Date, calendar: Calendar = .current) {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        // Read the wall clock, so daylight-saving jumps never move the 4 am line.
        let parts = gregorian.dateComponents([.year, .month, .day, .hour], from: now)
        let date = CivilDate.ordinal(year: parts.year!, month: parts.month!, day: parts.day!)
        self.init(ordinal: parts.hour! < Self.rolloverHour ? date - 1 : date)
    }

    /// A whim day from date parts, or `nil` if the date does not exist.
    public init?(year: Int, month: Int, day: Int) {
        guard (1 ... 12).contains(month), (1 ... CivilDate.daysIn(month: month, year: year)).contains(day) else {
            return nil
        }
        self.init(ordinal: CivilDate.ordinal(year: year, month: month, day: day))
    }

    /// Parses `yyyy-MM-dd`.
    public init?(_ string: String) {
        let parts = string.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 3, parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
              let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]) else { return nil }
        self.init(year: year, month: month, day: day)
    }

    public var year: Int { CivilDate.parts(ordinal).year }
    public var month: Int { CivilDate.parts(ordinal).month }
    public var day: Int { CivilDate.parts(ordinal).day }

    public var next: WhimDay { advanced(by: 1) }
    public var previous: WhimDay { advanced(by: -1) }
    public func advanced(by days: Int) -> WhimDay { WhimDay(ordinal: ordinal + days) }
    public func distance(to other: WhimDay) -> Int { other.ordinal - ordinal }

    public static func < (lhs: WhimDay, rhs: WhimDay) -> Bool { lhs.ordinal < rhs.ordinal }
}

extension WhimDay: CustomStringConvertible {
    public var description: String {
        let date = CivilDate.parts(ordinal)
        func pad(_ number: Int, _ width: Int) -> String {
            let digits = String(number)
            return String(repeating: "0", count: max(0, width - digits.count)) + digits
        }
        return "\(pad(date.year, 4))-\(pad(date.month, 2))-\(pad(date.day, 2))"
    }
}

extension WhimDay: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let string = try container.decode(String.self)
        guard let day = WhimDay(string) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Expected yyyy-MM-dd, got \(string)")
        }
        self = day
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}

/// Gregorian date arithmetic on plain integers (Howard Hinnant's civil-from-days algorithms).
enum CivilDate {
    static func isLeap(_ year: Int) -> Bool { (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 }

    static func daysIn(month: Int, year: Int) -> Int {
        switch month {
        case 2: isLeap(year) ? 29 : 28
        case 4, 6, 9, 11: 30
        default: 31
        }
    }

    static func ordinal(year: Int, month: Int, day: Int) -> Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = (month + 9) % 12
        let doy = (153 * mp + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146_097 + doe - 719_468
    }

    static func parts(_ ordinal: Int) -> (year: Int, month: Int, day: Int) {
        let z = ordinal + 719_468
        let era = (z >= 0 ? z : z - 146_096) / 146_097
        let doe = z - era * 146_097
        let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let day = doy - (153 * mp + 2) / 5 + 1
        let month = mp < 10 ? mp + 3 : mp - 9
        let year = yoe + era * 400 + (month <= 2 ? 1 : 0)
        return (year, month, day)
    }
}
