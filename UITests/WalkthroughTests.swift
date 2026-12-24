import XCTest

/// Walks through the app like a person, and takes a picture of every designed screen.
final class WalkthroughTests: PretendAppCase {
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
        XCTAssertTrue(app.buttons["Subscribe for $4.99 a month"].waitForExistence(timeout: 10))
        tap("buy")
        XCTAssertTrue(app.staticTexts["All six moves are open."].waitForExistence(timeout: 15))
        XCTAssertTrue(app.buttons["move-squats"].isSelected)
        keep("bought")

        tap("programs")
        tap("program-legs-first")
        tap("follow")
        XCTAssertTrue(app.staticTexts["Day 1 of 28: squats, 0 of 1 set"].waitForExistence(timeout: 5))
        keep("following")
    }

    func testAPushUpThatDoesntCountSaysWhy() async throws {
        try await open(28)
        let miss = app.descendants(matching: .any)["miss"].firstMatch
        XCTAssertTrue(miss.waitForExistence(timeout: 15))
        XCTAssertTrue(miss.label.contains("Go lower"), miss.label)
        keep("screen-28")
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
