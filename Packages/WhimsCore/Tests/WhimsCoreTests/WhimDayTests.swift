import Foundation
import Testing
import WhimsCore

@Suite("WhimDay")
struct WhimDayTests {
    let newYork: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }()

    func date(_ string: String, in calendar: Calendar) -> Date {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.date(from: string)!
    }

    @Test func afternoonBelongsToThatDate() {
        let day = WhimDay(now: date("2026-12-20 15:00", in: newYork), calendar: newYork)
        #expect(day == WhimDay(year: 2026, month: 12, day: 20))
    }

    @Test func beforeFourAmBelongsToYesterday() {
        let day = WhimDay(now: date("2026-12-21 03:59", in: newYork), calendar: newYork)
        #expect(day == WhimDay(year: 2026, month: 12, day: 20))
    }

    @Test func fourAmRollsOver() {
        let day = WhimDay(now: date("2026-12-21 04:00", in: newYork), calendar: newYork)
        #expect(day == WhimDay(year: 2026, month: 12, day: 21))
    }

    @Test func graceCrossesYearBoundary() {
        let day = WhimDay(now: date("2027-01-01 01:30", in: newYork), calendar: newYork)
        #expect(day == WhimDay(year: 2026, month: 12, day: 31))
    }

    @Test func springForwardMorningStillRollsAtFourWallClock() {
        // US clocks jump from 2:00 to 3:00 on 2027-03-14.
        let day = WhimDay(now: date("2027-03-14 04:30", in: newYork), calendar: newYork)
        #expect(day == WhimDay(year: 2027, month: 3, day: 14))
    }

    @Test func fallBackNightStaysOnYesterday() {
        // US clocks fall back from 2:00 to 1:00 on 2027-11-07.
        let day = WhimDay(now: date("2027-11-07 03:30", in: newYork), calendar: newYork)
        #expect(day == WhimDay(year: 2027, month: 11, day: 6))
    }

    @Test func usesTheCalendarsTimeZone() throws {
        var tokyo = Calendar(identifier: .gregorian)
        tokyo.timeZone = try #require(TimeZone(identifier: "Asia/Tokyo"))
        // 2026-12-20 15:00 in New York is 2026-12-21 05:00 in Tokyo.
        let instant = date("2026-12-20 15:00", in: newYork)
        #expect(WhimDay(now: instant, calendar: tokyo) == WhimDay(year: 2026, month: 12, day: 21))
    }

    @Test func rejectsImpossibleDates() {
        #expect(WhimDay(year: 2026, month: 2, day: 29) == nil)
        #expect(WhimDay(year: 2028, month: 2, day: 29) != nil)
        #expect(WhimDay(year: 2026, month: 13, day: 1) == nil)
        #expect(WhimDay(year: 2026, month: 4, day: 31) == nil)
    }

    @Test func ordersChronologically() throws {
        let first = try #require(WhimDay(year: 2026, month: 12, day: 31))
        let second = try #require(WhimDay(year: 2027, month: 1, day: 1))
        #expect(first < second)
        #expect(first.next == second)
        #expect(second.previous == first)
        #expect(first.advanced(by: 60) == WhimDay(year: 2027, month: 3, day: 1))
        #expect(first.distance(to: second) == 1)
    }

    @Test func codesAsPlainDateString() throws {
        let day = try #require(WhimDay(year: 2027, month: 3, day: 5))
        let json = try JSONEncoder().encode([day])
        #expect(String(bytes: json, encoding: .utf8) == #"["2027-03-05"]"#)
        let back = try JSONDecoder().decode([WhimDay].self, from: json)
        #expect(back == [day])
    }

    @Test func rejectsMalformedStrings() {
        #expect(WhimDay("2027-3-5") == nil)
        #expect(WhimDay("2027-02-30") == nil)
        #expect(WhimDay("hello") == nil)
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([WhimDay].self, from: Data(#"["2027-13-01"]"#.utf8))
        }
    }

    @Test func descriptionMatchesCodedForm() {
        #expect(WhimDay(year: 2026, month: 1, day: 9)?.description == "2026-01-09")
    }
}
