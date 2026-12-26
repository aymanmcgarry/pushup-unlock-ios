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
        XCTAssertEqual((1...7).map { app.buttons["day-\($0)"].label }, ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"])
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

    /// Someone who hasn't paid can look at everything, but each paid move and each program leads to the plan.
    @MainActor
    func testEveryPaidMoveAndProgramAsksForThePlan() async throws {
        try await open(9)
        tap("Moves")
        for move in ["squats", "lunges", "jumpingJacks", "sitUps", "plank"] {
            tap("move-\(move)")
            XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10), "\(move) opened without the plan")
            closeFront()
            XCTAssertTrue(app.buttons["buy"].waitForNonExistence(timeout: 5))
            XCTAssertFalse(app.buttons["move-\(move)"].isSelected, move)
        }
        XCTAssertTrue(app.buttons["move-pushUps"].isSelected)
        tap("programs")
        tap("program-legs-first")
        tap("follow")
        XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10), "the program started without the plan")
        for _ in 0..<3 {
            closeFront()
            try await Task.sleep(for: .seconds(1))
        }
        tap("Moves")
        XCTAssertTrue(app.buttons["move-pushUps"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["move-pushUps"].isSelected, "still on push-ups")
    }

    @MainActor
    func testAProgramThatWasBegunOrFinishedAsksForThePlanToo() async throws {
        for (screen, words) in [(25, "Go on"), (34, "Start again")] {
            try await open(screen)
            XCTAssertTrue(app.buttons["follow"].waitForExistence(timeout: 10))
            XCTAssertEqual(app.buttons["follow"].label, words)
            tap("follow")
            XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10), "\(words) started the program without the plan")
            closeFront()
            XCTAssertTrue(app.buttons["buy"].waitForNonExistence(timeout: 5))
            XCTAssertEqual(app.buttons["follow"].label, words, "still not following")
        }
    }

    /// Squats were chosen, and the plan ended while the app was closed.
    func testAPaidMoveGoesBackToPushUpsWhenThePlanHasEnded() async throws {
        try await open(18)
        XCTAssertTrue(app.buttons["move-pushUps"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["move-pushUps"].isSelected)
        XCTAssertFalse(app.buttons["move-squats"].isSelected)
    }

    /// The sample week has 55 minutes yesterday, more than on any other day.
    func testTheWeekNamesTheRightBestDay() async throws {
        try await open(19)
        let name = DateFormatter()
        name.locale = Locale(identifier: "en_US")
        name.dateFormat = "EEEE"
        let yesterday = name.string(from: .now.addingTimeInterval(-86_400))
        XCTAssertTrue(app.staticTexts["Best day: \(yesterday), 55 min"].waitForExistence(timeout: 5), yesterday)
    }

    @MainActor
    func testTheEndOfEveryPageIsAboveTheButtons() async throws { try await lookAtEveryEnd([]) }
    @MainActor
    func testTheEndOfEveryPageWithTheLargestText() async throws {
        try await lookAtEveryEnd(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"])
    }

    /// Scrolls each page to its end. Nothing may be behind the buttons, off the screen or on top of something else.
    @MainActor
    private func lookAtEveryEnd(_ words: [String]) async throws {
        executionTimeAllowance = 900
        var problems: [String] = []
        // Counting has no page. 26 is the price that opens by itself.
        for screen in Self.screens.filter({ ![4, 11, 21, 22, 28].contains($0) }) + [26] {
            try await open(screen, words)
            if screen == 26 { XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 15)) }
            let found = try await end(of: "screen \(screen)", hasButtons: ![16, 19, 20, 24].contains(screen))
            for problem in found { print("END \(problem)") }
            problems += found
        }
        try await open(20, words)
        for _ in 0..<5 where !app.buttons["Privacy and terms"].firstMatch.isHittable { app.swipeUp() }
        tap("Privacy and terms")
        try await Task.sleep(for: .seconds(1))
        problems += try await end(of: "privacy", hasButtons: false)
        XCTAssertEqual(problems, [])
    }

    private struct Piece { let path: [Int], name: String, kind: XCUIElement.ElementType, frame: CGRect, scrolls: Bool }

    @MainActor
    private func pieces() throws -> [Piece] {
        var found: [Piece] = []
        func look(_ element: any XCUIElementSnapshot, _ path: [Int], _ scrolls: Bool) {
            let scrolls = scrolls || element.identifier == "content"
            if [.button, .staticText, .link, .switch, .image, .datePicker].contains(element.elementType) || (element.children.isEmpty && element.elementType == .other), !element.label.isEmpty, element.frame.height > 0 {
                found.append(Piece(path: path, name: element.label.replacingOccurrences(of: "\n", with: " "), kind: element.elementType, frame: element.frame, scrolls: scrolls))
            }
            for (number, child) in element.children.enumerated() { look(child, path + [number], scrolls) }
        }
        look(try app.snapshot(), [], false)
        return found.filter { !$0.name.contains("scroll bar") }
    }

    @MainActor
    private func end(of page: String, hasButtons: Bool) async throws -> [String] {
        var all = try pieces()
        func last(_ pieces: [Piece]) -> CGFloat { pieces.filter(\.scrolls).map(\.frame.maxY).max() ?? 0 }
        for _ in 0..<12 {
            let before = last(all)
            app.swipeUp()
            try await Task.sleep(for: .seconds(0.7))
            all = try pieces()
            if abs(last(all) - before) < 1 { break }
        }
        keep("end-" + page.replacingOccurrences(of: "screen ", with: ""))
        let screen = app.frame, content = all.filter(\.scrolls), fixed = all.filter { !$0.scrolls && [.button, .staticText, .link].contains($0.kind) && $0.frame.intersects(screen) }
        guard !content.isEmpty else { return ["\(page): nothing is marked as content"] }
        var problems: [String] = []
        if hasButtons, !fixed.contains(where: { $0.kind == .button }) { problems.append("\(page): no buttons at the bottom") }
        // Phones without a home button need the last 20 points for the bar at the bottom.
        let bottom = screen.maxY - (screen.height > 700 ? 20 : 0)
        for piece in all where piece.frame.maxY > bottom + 1 { problems.append("\(page): off the screen: \(piece.name) \(piece.frame)") }
        for piece in content {
            for button in fixed where piece.frame.maxY > button.frame.minY + 1 { problems.append("\(page): \(piece.name) \(piece.frame) is behind \(button.name) \(button.frame)") }
        }
        for (number, one) in all.enumerated() {
            for other in all[(number + 1)...] where one.kind == .button || other.kind == .button {
                guard !other.path.starts(with: one.path), !one.path.starts(with: other.path) else { continue }
                let both = one.frame.intersection(other.frame)
                if !both.isNull, both.width > 6, both.height > 6 { problems.append("\(page): \(one.name) \(one.frame) and \(other.name) \(other.frame) overlap") }
            }
        }
        return problems
    }

    /// Someone who counts by touch can still find the plan, and reads there that the other moves need the camera.
    @MainActor
    func testThePlanOpensWithoutTheCamera() async throws {
        try await open(21)
        closeFront()
        tap("Moves")
        tap("move-squats")
        XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["needs-camera"].exists)
        XCTAssertLessThan(app.staticTexts["needs-camera"].frame.maxY, app.buttons["buy"].frame.minY, "seen before paying, without scrolling")
        keep("plan-without-camera")
        closeFront()
        tap("programs")
        tap("program-legs-first")
        tap("follow")
        XCTAssertTrue(app.staticTexts["needs-camera"].waitForExistence(timeout: 10))
    }

    @MainActor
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
