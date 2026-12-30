import XCTest

/// Smoke tests for the card list (TEST-006).
final class CardsListUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// A model gets a permanent ID when it's first saved. If it's opened before that, its page loses it at the next save.
    /// Leaving the app makes SwiftData save.
    @MainActor
    func testNewCardStaysOpenAfterSaving() {
        let app = XCUIApplication.launchForTesting()
        app.createAndOpenCard()
        app.buttons["Raise Player 1’s Score"].firstMatch.tap()

        app.leaveAndReturn()

        XCTAssertTrue(app.buttons["Next Hole"].waitForExistence(timeout: 5))
        app.goToNextHole(expecting: 2)
    }

    @MainActor
    func testNewPlayerStaysOpenAfterSaving() {
        let app = XCUIApplication.launchForTesting()
        let addPlayer = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Player'")).firstMatch
        XCTAssertTrue(addPlayer.waitForExistence(timeout: 10))
        addPlayer.tap()
        app.buttons["Player 1"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["No Stats Yet"].waitForExistence(timeout: 5))

        app.leaveAndReturn()

        let name = app.textFields.firstMatch
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText("X")
        XCTAssertEqual(app.state, .runningForeground)
        XCTAssertTrue(app.staticTexts["No Stats Yet"].exists)
    }

    /// The list and the scoresheet are only side by side on iPad, so the open card can only be deleted there.
    @MainActor
    func testDeletingTheOpenCardClosesItsScoresheet() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad, "Needs an iPad")
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication.launchForTesting()
        app.createAndOpenCard()

        app.cardRow.swipeLeft()
        app.buttons["Delete"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["This will permanently delete this card and its scores."].waitForExistence(timeout: 5))
        let deleteButtons = app.buttons.matching(identifier: "Delete")
        deleteButtons.element(boundBy: deleteButtons.count - 1).tap()

        XCTAssertTrue(app.staticTexts["No Card Selected"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Next Hole"].exists)

        // The list still works, once SwiftData has saved the delete.
        Thread.sleep(forTimeInterval: 3)
        app.createAndOpenCard()
    }
}
