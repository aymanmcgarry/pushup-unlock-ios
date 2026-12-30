import StoreKitTest
import XCTest

/// Settings > Manage subscription: a way to cancel must always open. A file of its own, because it needs a plan that was bought.
final class PlanPageTests: PretendAppCase {
    private let browser = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
    private var manage: XCUIElement { app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Manage subscription'")).firstMatch }

    @MainActor
    private func openSettings(_ words: [String] = []) async throws {
        browser.terminate()
        try await open(20, words)
        XCTAssertTrue(manage.waitForExistence(timeout: 15), "a bought plan shows Manage subscription")
        try await Task.sleep(for: .seconds(1))
    }

    @MainActor
    func testASecondPressOpensThePlanPageInTheBrowser() async throws {
        try await store.buyProduct(identifier: "app.palmsdown.allmoves.monthly")
        try await openSettings(["-planPageNeverComes"])
        manage.tap()
        XCTAssertFalse(browser.wait(for: .runningForeground, timeout: 8), "one press waits for Apple's page")
        manage.tap()
        XCTAssertTrue(browser.wait(for: .runningForeground, timeout: 60))
        keep("plan-page-in-browser")
    }

    @MainActor
    func testAFailureOpensThePlanPageInTheBrowserAtOnce() async throws {
        try await store.buyProduct(identifier: "app.palmsdown.allmoves.monthly")
        try await openSettings(["-planPageFails"])
        manage.tap()
        XCTAssertTrue(browser.wait(for: .runningForeground, timeout: 60))
    }

    /// The screen as 8 by 16 gray squares.
    @MainActor
    private func look() throws -> [UInt8] {
        var squares = [UInt8](repeating: 0, count: 8 * 16)
        let picture = try XCTUnwrap(XCUIScreen.main.screenshot().image.cgImage)
        squares.withUnsafeMutableBytes { bytes in
            let small = CGContext(data: bytes.baseAddress, width: 8, height: 16, bitsPerComponent: 8, bytesPerRow: 8, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)
            small?.interpolationQuality = .medium
            small?.draw(picture, in: CGRect(x: 0, y: 0, width: 8, height: 16))
        }
        return squares
    }

    /// The same screen gives 0, Apple's dark page 10 and its light one far more.
    @MainActor
    private func isCovered(_ settings: [UInt8]) throws -> Bool {
        zip(settings, try look()).map { abs(Int($0) - Int($1)) }.reduce(0, +) / settings.count >= 4
    }

    /// Apple draws its page outside the app, so the app's own buttons still count as visible under it. Only the picture tells. It is light on iOS 27 and dark on iOS 26.
    @MainActor
    private func planPageComes(over settings: [UInt8]) async throws -> Bool {
        for _ in 0..<20 {
            try await Task.sleep(for: .seconds(1))
            if try isCovered(settings) { return true }
        }
        return false
    }

    /// The real page: either it comes, also a second time, or another press opens the browser. Never neither.
    @MainActor
    func testApplesPlanPageOrTheBrowserAlwaysOpens() async throws {
        try await store.buyProduct(identifier: "app.palmsdown.allmoves.monthly")
        try await openSettings()
        for time in 1...2 {
            let settings = try look()
            manage.tap()
            let came = try await planPageComes(over: settings)
            keep("plan-page-\(time)")
            guard came else {
                print("PLAN PAGE: nothing came at press \(time), pressing again")
                manage.tap()
                return XCTAssertTrue(browser.wait(for: .runningForeground, timeout: 60))
            }
            print("PLAN PAGE: Apple's page came at press \(time)")
            // Its close button does nothing while the page is loading. Settings has its own in the same place, so press only while the page is there.
            for _ in 0..<10 where try isCovered(settings) {
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.12)).tap()
                try await Task.sleep(for: .seconds(4))
            }
            XCTAssertFalse(try isCovered(settings), "Settings is back")
        }
    }
}
