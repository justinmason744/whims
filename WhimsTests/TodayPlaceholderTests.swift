import Testing
import WhimsCore
@testable import Whims

@MainActor
struct TodayPlaceholderTests {
    @Test func showsTheScheduledMainWhim() throws {
        let day = try #require(WhimDay(year: 2027, month: 1, day: 4))
        let view = TodayPlaceholderView(day: day)
        #expect(view.schedule.dailyWhims(for: day).main == Schedule.bundled.dailyWhims(for: day).main)
        #expect(!view.schedule.dailyWhims(for: day).main.text.isEmpty)
    }
}
