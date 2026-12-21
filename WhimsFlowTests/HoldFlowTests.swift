import XCTest

/// The core loop through real touches: hold "I did it", the note sheet opens.
final class HoldFlowTests: XCTestCase {
    @MainActor
    func testHoldingIDidItOpensTheNoteSheet() {
        let app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "YES"]
        app.launch()

        let hold = app.buttons["I did it"]
        XCTAssertTrue(hold.waitForExistence(timeout: 15))
        hold.press(forDuration: 2.2)

        XCTAssertTrue(app.navigationBars["Add a note"].waitForExistence(timeout: 6), "The note sheet never opened after the hold")
    }

    @MainActor
    func testLettingGoEarlyDoesNotFinish() {
        let app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "YES"]
        app.launch()

        let hold = app.buttons["I did it"]
        XCTAssertTrue(hold.waitForExistence(timeout: 15))
        hold.press(forDuration: 0.4)

        XCTAssertFalse(app.navigationBars["Add a note"].waitForExistence(timeout: 2.5))
        XCTAssertTrue(hold.exists)
    }
}
