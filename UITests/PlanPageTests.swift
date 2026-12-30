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

    /// Apple draws its page outside the app, so the app's own buttons still count as visible under it. Settings is dark and Apple's page is light.
    @MainActor
    private func planPageComes() async throws -> Bool {
        for _ in 0..<20 {
            try await Task.sleep(for: .seconds(1))
            var gray: UInt8 = 0
            let dot = CGContext(data: &gray, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 1, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)
            dot?.interpolationQuality = .medium
            dot?.draw(try XCTUnwrap(XCUIScreen.main.screenshot().image.cgImage), in: CGRect(x: 0, y: 0, width: 1, height: 1))
            if gray > 128 { return true }
        }
        return false
    }

    /// The real page: either it comes, also a second time, or another press opens the browser. Never neither.
    @MainActor
    func testApplesPlanPageOrTheBrowserAlwaysOpens() async throws {
        try await store.buyProduct(identifier: "app.palmsdown.allmoves.monthly")
        try await openSettings()
        for time in 1...2 {
            manage.tap()
            let came = try await planPageComes()
            keep("plan-page-\(time)")
            guard came else {
                print("PLAN PAGE: nothing came at press \(time), pressing again")
                manage.tap()
                return XCTAssertTrue(browser.wait(for: .runningForeground, timeout: 60))
            }
            print("PLAN PAGE: Apple's page came at press \(time)")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.12)).tap() // its close button
            try await Task.sleep(for: .seconds(3))
        }
    }
}
