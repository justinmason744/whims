import XCTest

/// Walks the app and saves a screenshot of each screen, for design review.
/// Runs only when WHIMS_SHOTS names a folder (pass TEST_RUNNER_WHIMS_SHOTS to xcodebuild).
final class TourTests: XCTestCase {
    private var folder: URL?
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        guard let path = ProcessInfo.processInfo.environment["WHIMS_SHOTS"], !path.isEmpty else {
            throw XCTSkip("Set WHIMS_SHOTS to save the tour")
        }
        folder = URL(fileURLWithPath: path)
        try FileManager.default.createDirectory(at: folder!, withIntermediateDirectories: true)
        continueAfterFailure = true
    }

    private func shot(_ name: String, after delay: TimeInterval = 1.2) {
        Thread.sleep(forTimeInterval: delay)
        let data = XCUIScreen.main.screenshot().pngRepresentation
        try? data.write(to: folder!.appendingPathComponent("\(name).png"))
    }

    @MainActor
    func testTodayTour() {
        app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "YES"]
        app.launch()
        let hold = app.buttons["I did it"]
        _ = hold.waitForExistence(timeout: 15)
        shot("01-today-open", after: 2.5)
        app.swipeLeft()
        shot("02-today-swiped", after: 0.5)
        shot("03-today-swiped-settled", after: 1.6)
        app.swipeRight()
        hold.press(forDuration: 2.2)
        shot("04-fill-a", after: 1.1)
        shot("04-fill-b", after: 0.3)
        _ = app.navigationBars["Add a note"].waitForExistence(timeout: 6)
        shot("04-note-sheet", after: 1.8)
        app.buttons["Giddy"].firstMatch.tap()
        shot("04b-note-feeling", after: 1.2)
        let line = app.textFields.firstMatch
        line.tap()
        line.typeText("Talked to a nurse about her garden")
        shot("04c-note-typing", after: 1)
        app.buttons["Save"].firstMatch.tap()
        shot("04d-audience", after: 1.5)
        app.buttons["Save note"].firstMatch.tap()
        shot("04e-after-save", after: 2.5)
        let notNow = app.buttons["Not now, keep it on this phone"]
        if notNow.waitForExistence(timeout: 4) {
            shot("05-sign-in", after: 1.2)
            notNow.tap()
        }
        shot("05-done-top", after: 2)
        for index in 1 ... 6 {
            app.swipeUp(velocity: .slow)
            shot(String(format: "06-feed-%02d", index), after: 1.2)
        }
        app.buttons["Your code"].firstMatch.tap()
        shot("07-your-code", after: 2)
    }

    @MainActor
    func testOnboardingTour() {
        app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "NO"]
        app.launch()
        shot("10-onboarding-1", after: 1.0)
        shot("10-onboarding-1b", after: 3.0)
        for step in 2 ... 5 {
            let next = app.buttons["Next"]
            if next.waitForExistence(timeout: 4) {
                Thread.sleep(forTimeInterval: 1.3)
                next.tap()
            }
            shot("1\(step)-onboarding-\(step)a", after: 0.7)
            shot("1\(step)-onboarding-\(step)b", after: 2.6)
        }
    }

    @MainActor
    func testTodayPagerTour() {
        app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "YES"]
        app.launch()
        _ = app.buttons["I did it"].waitForExistence(timeout: 15)
        shot("30-today-1", after: 2.5)
        app.swipeLeft()
        shot("30-today-2-mid", after: 0.15)
        shot("30-today-2", after: 2.2)
        app.swipeLeft()
        shot("30-today-3", after: 2.2)
    }

    @MainActor
    func testInviteSheetTour() {
        app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "NO", "-whims.onboardingStep", "4"]
        app.launch()
        let skip = app.buttons["Skip"]
        _ = skip.waitForExistence(timeout: 6)
        skip.tap()
        let invite = app.staticTexts["Whims are better with a friend."]
        XCTAssertTrue(invite.waitForExistence(timeout: 20))
        shot("18-invite-sheet", after: 2.0)
    }

    @MainActor
    func testCustomFeelingTour() {
        app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "YES"]
        app.launch()
        let hold = app.buttons["I did it"]
        _ = hold.waitForExistence(timeout: 15)
        hold.press(forDuration: 2.2)
        _ = app.navigationBars["Add a note"].waitForExistence(timeout: 6)
        Thread.sleep(forTimeInterval: 1)
        let custom = app.buttons["Something else"].firstMatch
        app.buttons["Proud"].firstMatch.swipeLeft(velocity: .fast)
        app.buttons["Awkward"].firstMatch.swipeLeft(velocity: .fast)
        Thread.sleep(forTimeInterval: 1)
        custom.tap()
        _ = app.navigationBars["Draw a feeling"].waitForExistence(timeout: 4)
        shot("20-custom-face", after: 1.5)
        app.buttons["Draw your own face"].tap()
        shot("21-custom-draw-empty", after: 0.8)
        let canvas = app.otherElements["Your feeling's character"]
        let start = canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.42, dy: 0.42))
        start.press(forDuration: 0.05, thenDragTo: canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.43, dy: 0.47)))
        let eye = canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.58, dy: 0.42))
        eye.press(forDuration: 0.05, thenDragTo: canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.57, dy: 0.47)))
        let mouth = canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.42, dy: 0.55))
        mouth.press(forDuration: 0.05, thenDragTo: canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.58, dy: 0.56)))
        shot("22-custom-drawn", after: 1)
        app.buttons["Paint"].tap()
        app.buttons.matching(NSPredicate(format: "label == ''")).element(boundBy: 6).tap()
        shot("23-custom-paint", after: 1)
        app.buttons["Line"].tap()
        shot("24-custom-line", after: 1)
        app.buttons["Shape"].tap()
        app.buttons["Heart outline"].tap()
        shot("25-custom-shape", after: 1.2)
        let name = app.textFields["Name it"]
        name.tap()
        name.typeText("cozy")
        app.buttons["Done"].firstMatch.tap()
        shot("26-note-with-custom", after: 1.5)
    }

    @MainActor
    func testYouPageTour() {
        app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "YES"]
        app.launch()
        app.tabBars.buttons["You"].tap()
        shot("40-you-calendar", after: 2.5)
        let done = app.descendants(matching: .any).matching(NSPredicate(format: "label ENDSWITH ', done'")).element(boundBy: 3)
        if done.waitForExistence(timeout: 3) {
            done.tap()
            shot("42-you-day-sheet", after: 2)
            app.swipeDown(velocity: .fast)
            Thread.sleep(forTimeInterval: 1)
        }
        app.swipeDown(velocity: .slow)
        shot("40-you-earlier", after: 1.2)
        app.buttons["List"].firstMatch.tap()
        shot("41-you-list", after: 1.5)
        app.buttons["Justin"].firstMatch.tap()
        shot("43-you-edit-name", after: 1.2)
    }

    @MainActor
    func testYouTour() {
        app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "YES"]
        app.launch()
        app.tabBars.buttons["You"].tap()
        shot("30-you", after: 2.5)
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Friends'")).firstMatch.tap()
        shot("31-friends", after: 2)
        app.staticTexts["Maya"].firstMatch.tap()
        shot("32-friend", after: 2)
        app.buttons["Calendar"].tap()
        shot("32b-friend-calendar", after: 1.5)
        app.tabBars.buttons["You"].tap()
        app.tabBars.buttons["You"].tap()
        _ = app.buttons["Settings"].firstMatch.waitForExistence(timeout: 4)
        app.buttons["Settings"].firstMatch.tap()
        shot("33-settings", after: 2)
        app.staticTexts["Who sees what"].firstMatch.tap()
        shot("35-privacy", after: 1.5)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.staticTexts["References"].firstMatch.tap()
        shot("36-references", after: 3)
        app.swipeUp(velocity: .slow)
        shot("37-references-2", after: 2)
        app.swipeUp(velocity: .slow)
        shot("38-references-3", after: 2)
    }

    @MainActor
    func testFriendsTour() {
        app = XCUIApplication()
        app.launchArguments += ["-whims.onboarded", "YES"]
        app.launch()
        app.tabBars.buttons["You"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Friends'")).firstMatch.tap()
        shot("50-friends", after: 1.5)
        let accept = app.buttons["Accept"].firstMatch
        if accept.waitForExistence(timeout: 3) {
            accept.tap()
            shot("51-friends-accepted", after: 0.6)
        }
        app.buttons.matching(NSPredicate(format: "label CONTAINS 'Show your code'")).firstMatch.tap()
        shot("52-your-code", after: 2)
    }
}
