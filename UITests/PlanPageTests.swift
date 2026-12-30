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

    /// The real page: either it covers Settings, or a second press opens the browser. Never neither.
    @MainActor
    func testApplesPlanPageOrTheBrowserAlwaysOpens() async throws {
        try await store.buyProduct(identifier: "app.palmsdown.allmoves.monthly")
        try await openSettings()
        manage.tap()
        try await Task.sleep(for: .seconds(12))
        keep("plan-page")
        guard manage.isHittable else { return print("PLAN PAGE: Apple's page came") }
        print("PLAN PAGE: nothing came, pressing again")
        manage.tap()
        XCTAssertTrue(browser.wait(for: .runningForeground, timeout: 60))
    }
}
