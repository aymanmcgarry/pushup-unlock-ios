import StoreKitTest
import XCTest

/// Opens the app with its stand-in camera and Screen Time, for the tests in the other files.
class PretendAppCase: XCTestCase {
    var app: XCUIApplication!
    var store: SKTestSession!

    override func setUpWithError() throws {
        continueAfterFailure = false
        store = try SKTestSession(configurationFileNamed: "PalmsDown")
        store.resetToDefaultState()
        store.clearTransactions()
        store.disableDialogs = true
        app = XCUIApplication()
        app.launchArguments = ["-pretend"]
    }

    /// Apple's test store often sells nothing in simulators from iOS 26.3 on. Then the tests there stop before paying.
    var mustSell: Bool { if #available(iOS 26.3, *) { false } else { true } }

    func keep(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    func tap(_ name: String, wait: TimeInterval = 10) {
        XCTAssertTrue(app.buttons[name].firstMatch.waitForExistence(timeout: wait), "no button called \(name)")
        app.buttons[name].firstMatch.tap()
    }

    /// Pages underneath stay in the list, so the first "Close" can belong to a covered one.
    @MainActor
    func closeFront() {
        guard let front = app.buttons.matching(identifier: "Close").allElementsBoundByIndex.last(where: \.isHittable) else { return XCTFail("nothing to close") }
        front.tap()
    }

    /// Screens 3, 6, 7, 10 and 14 are drawn by Apple, so they can only be seen on a real iPhone.
    static let screens = [1, 2, 4, 5, 8, 9, 11, 12, 13, 15, 16, 17, 19, 20, 21, 22, 23, 24, 25, 27, 28, 29, 30, 31, 32, 33]

    @MainActor
    func open(_ screen: Int, _ extra: [String] = []) async throws {
        app.launchArguments = ["-pretend", "-demo", "\(screen)"] + extra
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
        let wait: Double = switch screen { case 4: 4.5; case 11: 8.5; case 22: 8.5; case 17: 3; case 28: 5; default: 1.2 }
        try await Task.sleep(for: .seconds(wait))
        if screen == 21 { for _ in 0..<4 { app.buttons["nose"].tap(); try await Task.sleep(for: .seconds(0.5)) } }
    }
}
