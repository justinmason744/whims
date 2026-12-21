import Foundation
import Testing
import WhimsCore

@Suite("Schedule")
struct ScheduleTests {
    static let start = WhimDay(year: 2027, month: 1, day: 1)!

    /// A tiny schedule with known contents, so answers come from the data, not the code.
    static let tiny = Data("""
    {"startsOn": "2027-01-01", "days": [
      {"kind": "stranger",
       "main":  {"id": "compliment", "text": "Compliment a stranger.", "linePrompt": "What did you say?"},
       "other": {"id": "good-morning", "text": "Say good morning to someone.", "linePrompt": "Who said it back?"}},
      {"kind": "wander",
       "main":  {"id": "new-route", "text": "Take a different route home.", "linePrompt": "What did you notice?"},
       "other": {"id": "sunset", "text": "Watch the sunset.", "linePrompt": "Where did you watch it?"}}
    ]}
    """.utf8)

    @Test func startDayGivesTheFirstEntry() throws {
        let schedule = try Schedule(data: Self.tiny)
        let today = schedule.dailyWhims(for: Self.start)
        #expect(today.day == Self.start)
        #expect(today.main.text == "Compliment a stranger.")
        #expect(today.main.kind == .stranger)
        #expect(today.other.text == "Say good morning to someone.")
        #expect(today.other.linePrompt == "Who said it back?")
    }

    @Test func cyclesWhenTheListRunsOut() throws {
        let schedule = try Schedule(data: Self.tiny)
        #expect(schedule.dailyWhims(for: Self.start.next).main.id == Whim.ID("new-route"))
        #expect(schedule.dailyWhims(for: Self.start.advanced(by: 2)).main.id == Whim.ID("compliment"))
        #expect(schedule.dailyWhims(for: Self.start.previous).main.id == Whim.ID("new-route"))
        #expect(schedule.dailyWhims(for: Self.start.advanced(by: -4)).main.id == Whim.ID("compliment"))
    }

    @Test func findsAWhimByID() throws {
        let schedule = try Schedule(data: Self.tiny)
        #expect(schedule.whim(id: Whim.ID("sunset"))?.kind == .wander)
        #expect(schedule.whim(id: Whim.ID("missing")) == nil)
    }

    @Test func rejectsTheSameKindTwiceInARow() {
        let data = Data("""
        {"startsOn": "2027-01-01", "days": [
          {"kind": "share", "main": {"id": "a", "text": "A.", "linePrompt": "A?"}, "other": {"id": "b", "text": "B.", "linePrompt": "B?"}},
          {"kind": "wander", "main": {"id": "c", "text": "C.", "linePrompt": "C?"}, "other": {"id": "d", "text": "D.", "linePrompt": "D?"}},
          {"kind": "share", "main": {"id": "e", "text": "E.", "linePrompt": "E?"}, "other": {"id": "f", "text": "F.", "linePrompt": "F?"}}
        ]}
        """.utf8)
        // Day 3 (share) wraps around to day 1 (share).
        #expect(throws: Schedule.Invalid.sameKindTwiceInARow(dayIndex: 2)) { try Schedule(data: data) }
    }

    @Test func rejectsDuplicateIDs() {
        let data = Data("""
        {"startsOn": "2027-01-01", "days": [
          {"kind": "share", "main": {"id": "a", "text": "A.", "linePrompt": "A?"}, "other": {"id": "a", "text": "B.", "linePrompt": "B?"}},
          {"kind": "wander", "main": {"id": "c", "text": "C.", "linePrompt": "C?"}, "other": {"id": "d", "text": "D.", "linePrompt": "D?"}}
        ]}
        """.utf8)
        #expect(throws: Schedule.Invalid.duplicateID(Whim.ID("a"))) { try Schedule(data: data) }
    }

    @Test func rejectsEmptyAndMalformedData() {
        #expect(throws: Schedule.Invalid.empty) {
            try Schedule(data: Data(#"{"startsOn": "2027-01-01", "days": []}"#.utf8))
        }
        #expect(throws: Schedule.Invalid.unreadable) { try Schedule(data: Data("nope".utf8)) }
        #expect(throws: Schedule.Invalid.unreadable) {
            try Schedule(data: Data(#"{"startsOn": "2027-01-01", "days": [{"kind": "party"}]}"#.utf8))
        }
    }

    // MARK: The bundled list

    @Test func bundledListHasEnoughWhimsAcrossEveryKind() {
        let whims = Schedule.bundled.allWhims
        #expect(whims.count >= 30)
        for kind in Kind.allCases {
            #expect(whims.filter { $0.kind == kind }.count >= 4, "Too few \(kind) whims")
        }
    }

    @Test func bundledListNeverRepeatsAKindOnConsecutiveDays() {
        var day = Self.start.advanced(by: -40)
        for _ in 0 ..< 120 {
            let kind = Schedule.bundled.dailyWhims(for: day).main.kind
            #expect(Schedule.bundled.dailyWhims(for: day.next).main.kind != kind, "Repeat at \(day)")
            day = day.next
        }
    }

    /// Swiping to the other whim brings a different character (round 11).
    @Test func bundledOtherWhimHasItsOwnCharacter() {
        var day = Self.start
        for _ in 0 ..< 60 {
            let today = Schedule.bundled.dailyWhims(for: day)
            #expect(today.other.kind != today.main.kind)
            #expect(today.other.id != today.main.id)
            day = day.next
        }
    }

    @Test func bundledWhimsAreShortAndHaveALinePrompt() {
        for whim in Schedule.bundled.allWhims {
            #expect(!whim.text.isEmpty && whim.text.count <= 70, "\(whim.id)")
            #expect(whim.text.hasSuffix("."), "\(whim.id)")
            #expect(whim.linePrompt.hasSuffix("?"), "\(whim.id)")
        }
    }

    @Test func everyoneGetsTheSameWhimOnTheSameDay() throws {
        // Two independently loaded schedules agree, whatever device asks.
        let first = try Schedule(data: Self.tiny)
        let second = try Schedule(data: Self.tiny)
        let day = try #require(WhimDay(year: 2031, month: 6, day: 17))
        #expect(first.dailyWhims(for: day) == second.dailyWhims(for: day))
    }
}
