import XCTest

@MainActor
extension XCUIApplication {
    /// The app with an empty store in memory (DATA-005).
    static func launchForTesting() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()
        return app
    }

    /// Creates "Card 1" with Player 1 and Player 2, and opens its scoresheet.
    func createAndOpenCard() {
        let addCard = buttons["Add Card"]
        XCTAssertTrue(addCard.waitForExistence(timeout: 10))
        addCard.tap()

        let addPlayer = buttons["Add New Player"]
        XCTAssertTrue(addPlayer.waitForExistence(timeout: 5))
        addPlayer.tap()
        addPlayer.tap()
        buttons["Create"].tap()

        XCTAssertTrue(cardRow.waitForExistence(timeout: 5))
        cardRow.tap()
        XCTAssertTrue(buttons["Next Hole"].waitForExistence(timeout: 5))
    }

    var cardRow: XCUIElement {
        cells.containing(NSPredicate(format: "label CONTAINS 'Card 1'")).firstMatch
    }

    /// The player's score field on the hole that's showing. Neighbouring holes are loaded off screen, with the same labels.
    func scoreField(_ player: String) -> XCUIElement {
        let fields = textFields.matching(identifier: "\(player)’s Score")
        return (0 ..< fields.count).map(fields.element(boundBy:)).first(where: \.isHittable) ?? fields.firstMatch
    }

    func leaveAndReturn() {
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(wait(for: .runningBackground, timeout: 5) || wait(for: .runningBackgroundSuspended, timeout: 5))
        Thread.sleep(forTimeInterval: 2)
        activate()
        XCTAssertTrue(wait(for: .runningForeground, timeout: 5))
    }

    func goToNextHole(expecting hole: Int) {
        buttons["Next Hole"].tap()
        XCTAssertTrue(staticTexts["Hole \(hole)"].waitForExistence(timeout: 5))
        // Let the page finish scrolling before anything is tapped on it.
        Thread.sleep(forTimeInterval: 1)
    }
}
