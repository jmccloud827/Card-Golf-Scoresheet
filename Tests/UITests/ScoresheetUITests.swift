import XCTest

/// Smoke tests for entering scores (TEST-006).
final class ScoresheetUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// Every loaded hole has a field for each player, so Next once moved to a field on another hole.
    @MainActor
    func testKeyboardNextStaysOnTheHole() {
        let app = XCUIApplication.launchForTesting()
        app.createAndOpenCard()
        for hole in 2 ... 4 {
            app.goToNextHole(expecting: hole)
        }

        app.scoreField("Player 1").tap()
        app.buttons["Next"].firstMatch.tap()
        app.typeText("7")
        let canGoPastLastPlayer = app.buttons["Next"].firstMatch.isEnabled
        app.buttons["Dismiss Keyboard"].firstMatch.tap()

        XCTAssertEqual(app.scoreField("Player 2").value as? String, "7")
        app.goToNextHole(expecting: 5)
        XCTAssertEqual(app.scoreField("Player 2").value as? String, "0")
        XCTAssertFalse(canGoPastLastPlayer)
    }

    @MainActor
    func testStepperChangesTheScoreOnTapButNotOnSwipe() {
        let app = XCUIApplication.launchForTesting()
        app.createAndOpenCard()

        let raise = app.buttons["Raise Player 1’s Score"].firstMatch
        raise.tap()
        XCTAssertEqual(app.scoreField("Player 1").value as? String, "1")

        let start = raise.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -200)))
        XCTAssertEqual(app.scoreField("Player 1").value as? String, "1")

        app.buttons["Lower Player 1’s Score"].firstMatch.tap()
        XCTAssertEqual(app.scoreField("Player 1").value as? String, "0")

        raise.press(forDuration: 1.5)
        let held = Int(app.scoreField("Player 1").value as? String ?? "") ?? 0
        XCTAssertGreaterThan(held, 1, "Holding the button repeats")
    }
}
