import StoreKitTest
import XCTest

/// Walks through the app like a person, and takes a picture of every designed screen.
final class WalkthroughTests: XCTestCase {
    private var app: XCUIApplication!
    private var store: SKTestSession!

    override func setUpWithError() throws {
        continueAfterFailure = false
        store = try SKTestSession(configurationFileNamed: "LockIn")
        store.resetToDefaultState()
        store.clearTransactions()
        store.disableDialogs = true
        app = XCUIApplication()
        app.launchArguments = ["-pretend"]
    }

    private func keep(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    private func tap(_ name: String, wait: TimeInterval = 10) {
        XCTAssertTrue(app.buttons[name].firstMatch.waitForExistence(timeout: wait), "no button called \(name)")
        app.buttons[name].firstMatch.tap()
    }

    func testFirstOpenToOpenAppsToPaidMove() {
        app.launch()
        tap("Start")
        tap("Turn on the camera")
        tap("Choose apps", wait: 20)
        tap("5")
        tap("Lock my apps")
        XCTAssertTrue(app.staticTexts["Your 6 apps are locked"].waitForExistence(timeout: 5))
        tap("Do 5 push-ups")
        XCTAssertTrue(app.staticTexts["Your apps are open"].waitForExistence(timeout: 20))
        tap("Done")
        XCTAssertTrue(app.staticTexts["Your 6 apps are open"].waitForExistence(timeout: 5))

        tap("Moves")
        tap("move-squats")
        XCTAssertTrue(app.buttons["Unlock five moves for $14.99"].waitForExistence(timeout: 10))
        tap("buy")
        XCTAssertTrue(app.staticTexts["All six moves are yours."].waitForExistence(timeout: 15))
        XCTAssertTrue(app.buttons["move-squats"].isSelected)
        keep("bought")
    }

    /// Screens 3, 6, 7, 10 and 14 are drawn by Apple, so they can only be seen on a real iPhone.
    func testPicturesOfEveryScreen() async throws {
        for screen in [1, 2, 4, 5, 8, 9, 11, 12, 13, 15, 16, 17, 19, 20, 21, 22, 23] {
            app.launchArguments = ["-pretend", "-demo", "\(screen)"]
            app.launch()
            let wait: Double = switch screen { case 4: 4.5; case 11: 8.5; case 22: 8.5; case 17: 3; default: 1.2 }
            try await Task.sleep(for: .seconds(wait))
            if screen == 21 { for _ in 0..<4 { app.buttons["Nose here"].tap(); try await Task.sleep(for: .seconds(0.5)) } }
            keep(String(format: "screen-%02d", screen))
        }
        try await store.buyProduct(identifier: "app.lockinpushups.moves")
        app.launchArguments = ["-pretend", "-demo", "18"]
        app.launch()
        try await Task.sleep(for: .seconds(2))
        keep("screen-18")
    }
}
