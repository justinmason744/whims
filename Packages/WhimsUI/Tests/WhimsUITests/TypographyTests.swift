import SwiftUI
import Testing
import WhimsUI

struct TypographyTests {
    @Test func scaleMatchesTheBoard() {
        let sizes = Dictionary(uniqueKeysWithValues: Typography.all.map { ($0.name, $0.size) })
        #expect(sizes == [
            "Display/Whim": 26, "Title/H1": 28, "Title/H2": 22,
            "Body/L": 17, "Body/M": 15, "Caption": 13, "Tab": 10
        ])
    }

    @Test(arguments: Typography.all)
    func trackingIsTightAndNeverLoose(style: Typography) {
        #expect(style.tracking <= 0)
        #expect(style.tracking >= -0.025)
    }

    @Test func trackingScalesWithSize() {
        #expect(Typography.whim.tracking(atSize: 26) == -0.52)
        #expect(Typography.whim.tracking(atSize: 52) == -1.04)
    }

    @Test func headlinesAreMedium() {
        #expect([Typography.whim, .title1, .title2].allSatisfy { $0.weight == .medium })
    }
}
