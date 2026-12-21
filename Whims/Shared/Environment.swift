import SwiftUI
import WhimsCore
import WhimsData

extension EnvironmentValues {
    @Entry var services: Services = .fake()
}

extension Date {
    /// "9:12" style, for notes.
    var shortTime: String { formatted(date: .omitted, time: .shortened) }

    /// "2h", "12m", or "Dec 13" for older ones.
    func relative(to now: Date = .now) -> String {
        let seconds = now.timeIntervalSince(self)
        if seconds < 60 { return "now" }
        if seconds < 3600 { return "\(Int(seconds / 60))m" }
        if seconds < 86400 { return "\(Int(seconds / 3600))h" }
        return formatted(.dateTime.month(.abbreviated).day())
    }
}

extension WhimDay {
    /// Midday on this day in the current calendar, for formatting.
    var date: Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .now
    }

    /// "Sunday, December 20"
    var longTitle: String { date.formatted(.dateTime.weekday(.wide).month(.wide).day()) }

    var monthTitle: String { date.formatted(.dateTime.month(.wide)) }

    /// 1 = Sunday.
    var weekday: Int { Calendar.current.component(.weekday, from: date) }

    var firstOfMonth: WhimDay { WhimDay(year: year, month: month, day: 1)! }

    var daysInMonth: Int { Calendar.current.range(of: .day, in: .month, for: date)?.count ?? 30 }

    var lastOfMonth: WhimDay { WhimDay(year: year, month: month, day: daysInMonth)! }

    func addingMonths(_ months: Int) -> WhimDay {
        let shifted = Calendar.current.date(byAdding: .month, value: months, to: firstOfMonth.date) ?? date
        let parts = Calendar.current.dateComponents([.year, .month], from: shifted)
        return WhimDay(year: parts.year!, month: parts.month!, day: 1)!
    }
}

extension Person {
    var firstName: String { name.split(separator: " ").first.map(String.init) ?? name }
}

/// "Maya", "Maya and Jordan", "Maya, Jordan and Sam", "Maya, Jordan and 3 others".
func namesList(_ names: [String]) -> String {
    switch names.count {
    case 0: return ""
    case 1: return names[0]
    case 2: return "\(names[0]) and \(names[1])"
    case 3: return "\(names[0]), \(names[1]) and \(names[2])"
    default: return "\(names[0]), \(names[1]) and \(names.count - 2) others"
    }
}
