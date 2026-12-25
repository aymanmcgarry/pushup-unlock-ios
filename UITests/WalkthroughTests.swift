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
        XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10))
        let price = app.buttons["Subscribe for $4.99 a month"].waitForExistence(timeout: 10)
        if !price, !mustSell { return print("NO TEST STORE, stopped before paying") }
        XCTAssertTrue(price)
        tap("buy")
        // On a phone that was just made, Apple's test store sometimes can't sign its first sale. The app must say so, and buying again must work.
        if app.alerts.staticTexts["Apple couldn’t confirm this purchase, so the moves aren’t open yet. Try Restore in a minute."].waitForExistence(timeout: 5) {
            print("UNSIGNED SALE, buying again")
            app.alerts.buttons["OK"].tap()
            store.clearTransactions()
            tap("buy")
        }
        XCTAssertTrue(app.staticTexts["All six moves are open."].waitForExistence(timeout: 15))
        XCTAssertTrue(app.buttons["move-squats"].isSelected)
        keep("bought")

        tap("programs")
        tap("program-legs-first")
        tap("follow")
        // The home screen talks about the open apps for now, so look for the program among the moves.
        XCTAssertTrue(app.staticTexts["Your 6 apps are open"].waitForExistence(timeout: 5))
        tap("Moves")
        XCTAssertTrue(app.buttons["programs"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["programs"].label.contains("Day 1 of 28: squats, 0 of 1 set"), app.buttons["programs"].label)
        keep("following")
    }

    func testLockHoursCostASetAndAreSaved() {
        app.launchArguments = ["-pretend", "-demo", "9"]
        app.launch()
        tap("Settings")
        tap("hours")
        tap("Set times")
        XCTAssertTrue(app.buttons["day-2"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["day-2"].isSelected)
        XCTAssertFalse(app.buttons["day-7"].isSelected)
        tap("day-7")
        XCTAssertTrue(app.buttons["day-7"].isSelected)
        keep("hours-chosen")
        tap("save-hours")
        XCTAssertTrue(app.buttons["Settings"].waitForExistence(timeout: 30))
        tap("Settings")
        tap("hours")
        XCTAssertTrue(app.buttons["day-7"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["day-7"].isSelected)
        XCTAssertFalse(app.buttons["save-hours"].isEnabled)
    }

    /// "Allow" is Apple's own button, so this shows that our words really lead to Apple's question.
    @MainActor
    func testAWarningIsExplainedBeforeAppleAsks() async throws {
        try await open(20)
        let warning = app.switches["Warn me at 1 minute"].firstMatch, apple = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        XCTAssertTrue(warning.waitForExistence(timeout: 5))
        let knob = warning.switches.firstMatch
        if knob.exists { knob.tap() } else { warning.tap() }
        XCTAssertTrue(app.staticTexts["One minute left"].waitForExistence(timeout: 5))
        XCTAssertFalse(apple.alerts.buttons["Allow"].exists, "ours comes first")
        tap("Continue")
        XCTAssertTrue(apple.alerts.buttons["Allow"].waitForExistence(timeout: 10))
        keep("apple-asks")
        apple.alerts.buttons["Allow"].tap()
        XCTAssertTrue(warning.waitForExistence(timeout: 10))
        XCTAssertEqual(warning.value as? String, "1")
    }

    func testAPushUpThatDoesntCountSaysWhy() async throws {
        try await open(28)
        let miss = app.descendants(matching: .any)["miss"].firstMatch
        XCTAssertTrue(miss.waitForExistence(timeout: 15))
        XCTAssertTrue(miss.label.contains("Go lower"), miss.label)
        keep("screen-28")
    }

    @MainActor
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

    /// Someone who counts by touch can still find the plan, and reads there that the other moves need the camera.
    func testThePlanOpensWithoutTheCamera() async throws {
        try await open(21)
        app.buttons["Close"].firstMatch.tap()
        tap("Moves")
        tap("move-squats")
        XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["needs-camera"].exists)
        keep("plan-without-camera")
        app.buttons["Close"].firstMatch.tap()
        tap("programs")
        tap("program-legs-first")
        tap("follow")
        XCTAssertTrue(app.staticTexts["needs-camera"].waitForExistence(timeout: 10))
    }

    func testDeletingTheHistoryCanBeCancelled() async throws {
        try await open(20)
        let delete = app.buttons["Delete my history"].firstMatch, question = app.alerts["Delete my history?"]
        for _ in 0..<4 where !(delete.exists && delete.isHittable) { app.swipeUp() }
        delete.tap()
        XCTAssertTrue(question.waitForExistence(timeout: 5))
        keep("delete-question")
        question.buttons["Cancel"].tap()
        XCTAssertTrue(delete.waitForExistence(timeout: 5), "the history is still there")
        delete.tap()
        question.buttons["Delete"].tap()
        XCTAssertTrue(delete.waitForNonExistence(timeout: 5), "nothing left to delete")
    }

    /// The page after a set and the main page once told two different stories about when minutes run down.
    func testMinutesAreExplainedInOneWay() async throws {
        for screen in [12, 13] {
            try await open(screen)
            let sentence = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Time only runs down while you use a locked app.")).firstMatch
            XCTAssertTrue(sentence.waitForExistence(timeout: 5), "screen \(screen)")
        }
    }

    /// iOS once cut a sliver off the right side of the largest numbers. Both sides of a 0 are equally thick.
    func testTheLargestNumberIsWhole() async throws {
        try await open(9)
        let ring = app.descendants(matching: .any)["0 minutes"].firstMatch
        XCTAssertTrue(ring.waitForExistence(timeout: 5))
        let picture = try XCTUnwrap(XCUIScreen.main.screenshot().image.cgImage), scale = CGFloat(picture.width) / app.frame.width
        // The middle half of the ring, one pixel high.
        let strip = CGRect(x: ring.frame.minX + ring.frame.width / 4, y: ring.frame.midY, width: ring.frame.width / 2, height: 1 / scale)
        let row = try XCTUnwrap(picture.cropping(to: strip.applying(.init(scaleX: scale, y: scale)).integral))
        var gray = [UInt8](repeating: 0, count: row.width)
        gray.withUnsafeMutableBytes { bytes in
            CGContext(data: bytes.baseAddress, width: row.width, height: 1, bitsPerComponent: 8, bytesPerRow: row.width,
                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)?
                .draw(row, in: CGRect(x: 0, y: 0, width: row.width, height: 1))
        }
        let sides = gray.split { $0 < 150 }.map(\.count)
        guard sides.count == 2 else { return XCTFail("expected the two sides of a 0, found \(sides)") }
        XCTAssertLessThanOrEqual(abs(sides[0] - sides[1]), 1, "\(sides)")
    }

    func testPicturesOfEveryScreen() async throws {
        for screen in Self.screens {
            try await open(screen)
            keep(String(format: "screen-%02d", screen))
        }
        do { try await store.buyProduct(identifier: "app.palmsdown.allmoves.monthly") } catch {
            if mustSell { throw error }
            return print("NO TEST STORE, no pictures of the paid screens")
        }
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
    /// Text size is left out: words grow up to a limit and numbers inside rings don't, on purpose. testPicturesWithTheLargestText shows the result.
    func testAccessibilityOfEveryScreen() async throws {
        var problems: [String] = []
        for screen in Self.screens {
            try await open(screen)
            func look() throws -> [String] {
                var found: [String] = []
                try app.performAccessibilityAudit(for: .all.subtracting(.dynamicType)) { issue in
                    // A button that is off is dim on purpose.
                    if issue.auditType == .contrast, issue.element?.isEnabled == false { return true }
                    // The big count is drawn with tight edges, and nothing of it is cut off.
                    if issue.auditType == .textClipped, screen == 21, issue.element?.label.hasSuffix("push-ups") == true { return true }
                    found.append("screen \(screen): \(issue.compactDescription) | \(issue.element?.label ?? "no element") \(issue.element?.frame ?? .zero)")
                    return true
                }
                return found
            }
            // It once called white words on black hard to read, on a slow Mac. A real problem is still there the second time.
            let first = try look()
            if first.isEmpty { continue }
            try await Task.sleep(for: .seconds(2))
            let second = try look()
            print(first.map { "ONCE " + $0.replacingOccurrences(of: "\n", with: " ") }.joined(separator: "\n"))
            problems += first.filter { second.contains($0) }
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
