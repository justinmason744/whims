import Foundation
import Testing
import WhimsCore

@Suite("Kind and Whim")
struct KindTests {
    @Test func thereAreFiveKindsInBrandOrder() {
        #expect(Kind.allCases == [.reachOut, .sayIt, .stranger, .share, .wander])
    }

    @Test func kindCodesAsItsCamelCaseName() throws {
        let json = try JSONEncoder().encode([Kind.reachOut, .sayIt])
        #expect(String(bytes: json, encoding: .utf8) == #"["reachOut","sayIt"]"#)
    }

    @Test func dailyWhimsPicksByChoice() throws {
        let today = try Schedule.bundled.dailyWhims(for: #require(WhimDay(year: 2027, month: 1, day: 1)))
        #expect(today.whim(for: .main) == today.main)
        #expect(today.whim(for: .other) == today.other)
        #expect(Choice.main.toggled == .other)
        #expect(Choice.other.toggled == .main)
    }
}
