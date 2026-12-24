import StoreKitTest
import XCTest

/// Walks through the app like a person, and takes a picture of every designed screen.
final class WalkthroughTests: XCTestCase {
    private var app: XCUIApplication!
    private var store: SKTestSession!

    override func setUpWithError() throws {
        continueAfterFailure = false
        store = try SKTestSession(configurationFileNamed: "PalmsDown")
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
        let opened = Date.now
        tap("Start")
        tap("Continue")
        XCTAssertTrue(app.staticTexts["It counted all three"].waitForExistence(timeout: 20))
        tap("Continue")
        tap("5")
        tap("Lock my apps")
        XCTAssertTrue(app.staticTexts["Your 6 apps are locked"].waitForExistence(timeout: 5))
        tap("Do 5 push-ups")
        XCTAssertTrue(app.staticTexts["Your apps are open"].waitForExistence(timeout: 20))
        print("FIRST USE: \(Int(Date.now.timeIntervalSince(opened))) seconds from opening the app to earned minutes")
        XCTAssertLessThan(Date.now.timeIntervalSince(opened), 120, "a new person gets there within 2 minutes")
        tap("Done")
        XCTAssertTrue(app.staticTexts["Your 6 apps are open"].waitForExistence(timeout: 5))

        tap("Moves")
        tap("move-squats")
        XCTAssertTrue(app.buttons["Open all moves for $4.99 a month"].waitForExistence(timeout: 10))
        tap("buy")
        XCTAssertTrue(app.staticTexts["All six moves are open."].waitForExistence(timeout: 15))
        XCTAssertTrue(app.buttons["move-squats"].isSelected)
        keep("bought")

        tap("programs")
        tap("program-2027-02")
        tap("follow")
        XCTAssertTrue(app.staticTexts["Day 1 of 28: squats, 0 of 1 set"].waitForExistence(timeout: 5))
        keep("following")
    }

    func testThePriceShowsItselfAndClosesBackToTheApp() async throws {
        try await open(26)
        XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 15))
        keep("screen-26")
        app.buttons["Close"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Your 6 apps are open"].waitForExistence(timeout: 5))
        XCUIDevice.shared.press(.home)
        app.activate()
        try await Task.sleep(for: .seconds(2))
        XCTAssertFalse(app.buttons["buy"].exists, "once ever")
    }

    /// Screens 3, 6, 7, 10 and 14 are drawn by Apple, so they can only be seen on a real iPhone.
    private static let screens = [1, 2, 4, 5, 8, 9, 11, 12, 13, 15, 16, 17, 19, 20, 21, 22, 23, 24, 25, 27]

    private func open(_ screen: Int, _ extra: [String] = []) async throws {
        app.launchArguments = ["-pretend", "-demo", "\(screen)"] + extra
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
        let wait: Double = switch screen { case 4: 4.5; case 11: 8.5; case 22: 8.5; case 17: 3; default: 1.2 }
        try await Task.sleep(for: .seconds(wait))
        if screen == 21 { for _ in 0..<4 { app.buttons["Nose here"].tap(); try await Task.sleep(for: .seconds(0.5)) } }
    }

    func testPicturesOfEveryScreen() async throws {
        for screen in Self.screens {
            try await open(screen)
            keep(String(format: "screen-%02d", screen))
        }
        try await store.buyProduct(identifier: "app.palmsdown.allmoves.monthly")
        for screen in [18, 20, 24, 25] {
            try await open(screen)
            try await Task.sleep(for: .seconds(1))
            keep("paid-\(screen)")
        }
    }

    func testPicturesWithTheLargestText() async throws {
        for screen in Self.screens where ![4, 11].contains(screen) {
            try await open(screen, ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"])
            keep(String(format: "large-%02d", screen))
        }
    }

    /// The screens in the languages that are switched off for now.
    private func pictures(in language: String, _ region: String) async throws {
        for screen in Self.screens where ![4, 11].contains(screen) {
            try await open(screen, ["-AppleLanguages", "(\(language))", "-AppleLocale", region])
            keep(String(format: "\(language)-%02d", screen))
        }
    }
    func testPicturesInSpanish() async throws { try await pictures(in: "es-MX", "es_MX") }
    func testPicturesInPortuguese() async throws { try await pictures(in: "pt-BR", "pt_BR") }
    func testPicturesInJapanese() async throws { try await pictures(in: "ja", "ja_JP") }

    /// Every sentence twice as long. Shows where a longer language won't fit, and which words can't be translated yet.
    func testPicturesWithDoubleLengthWords() async throws {
        for screen in Self.screens where ![4, 11].contains(screen) {
            try await open(screen, ["-NSDoubleLocalizedStrings", "YES"])
            keep(String(format: "double-%02d", screen))
        }
    }

    /// Apple's own check for weak contrast, small buttons, cut-off words and buttons without a name.
    func testAccessibilityOfEveryScreen() async throws {
        var problems: [String] = []
        for screen in Self.screens {
            try await open(screen)
            try app.performAccessibilityAudit { issue in
                problems.append("screen \(screen): \(issue.compactDescription) | \(issue.element?.debugDescription.prefix(160) ?? "no element")")
                return true
            }
        }
        print(problems.map { "AUDIT " + $0.replacingOccurrences(of: "\n", with: " ") }.joined(separator: "\n"))
        XCTAssertEqual(problems.count, 0, "the list is above, each line starts with AUDIT")
    }

    /// Taps all over the app for a while. It must not crash or get stuck.
    func testTappingAroundAtRandom() {
        var dice = SystemRandomNumberGenerator()
        app.launchArguments = ["-pretend", "-demo", "9"]
        app.launch()
        let end = Date.now.addingTimeInterval(90)
        while Date.now < end {
            // Links to Apple's terms leave the app.
            if app.state != .runningForeground { app.activate() }
            app.coordinate(withNormalizedOffset: CGVector(dx: .random(in: 0.05...0.95, using: &dice), dy: .random(in: 0.08...0.95, using: &dice))).tap()
        }
        app.activate()
        XCTAssertEqual(app.state, .runningForeground)
        XCTAssertGreaterThan(app.buttons.count, 0)
    }
}
