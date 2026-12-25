import XCTest

/// Pictures of the screens in the languages that are switched off for now. Slow, so Check runs them only when asked for "languages".
final class LanguageTests: PretendAppCase {
    private func pictures(_ language: String, _ region: String) async throws {
        for screen in Self.screens where ![4, 11, 22].contains(screen) {
            try await open(screen, ["-AppleLanguages", "(\(language))", "-AppleLocale", region])
            keep(String(format: "\(language)-%02d", screen))
        }
    }

    func testSpanish() async throws { try await pictures("es-MX", "es_MX") }
    func testPortuguese() async throws { try await pictures("pt-BR", "pt_BR") }
    func testJapanese() async throws { try await pictures("ja", "ja_JP") }
    func testGerman() async throws { try await pictures("de", "de_DE") }
    func testFrench() async throws { try await pictures("fr", "fr_FR") }
    func testSpanishInSpain() async throws { try await pictures("es-ES", "es_ES") }
    func testItalian() async throws { try await pictures("it", "it_IT") }
    func testKorean() async throws { try await pictures("ko", "ko_KR") }
    func testChinese() async throws { try await pictures("zh-Hant", "zh_TW") }

    // MARK: Arabic, which also runs from right to left

    private static let saudi = ["-AppleLanguages", "(ar)", "-AppleLocale", "ar_SA"]
    private static let mainScreens = [1, 5, 8, 9, 12, 16, 17, 19, 20, 24, 25, 28, 29, 33]
    /// Names that stay in Latin letters.
    private static let names = #/Palms Down|iPhone|Apple|App Store|Numbers|Excel|Lexend, .* 1\.1/#

    /// What a program can see: English left over, words past the edge, a layout that didn't turn around, cut-off words.
    private func arabicProblems(_ screen: Int) throws -> [String] {
        var problems: [String] = []
        let window = app.windows.firstMatch.frame
        func look(_ piece: XCUIElementSnapshot) {
            if [.staticText, .button, .switch].contains(piece.elementType), !piece.label.isEmpty {
                if piece.label.replacing(Self.names, with: "").contains(#/[A-Za-z]{2}/#) { problems.append("English: \(piece.label)") }
                if piece.frame.width > 0, piece.frame.minX < -1 || piece.frame.maxX > window.width + 1 { problems.append("past the edge: \(piece.label) \(piece.frame)") }
            }
            piece.children.forEach(look)
        }
        look(try app.snapshot())
        if [16, 19, 20, 24, 29].contains(screen), app.buttons["إغلاق"].firstMatch.frame.midX > window.midX { problems.append("the close button is still on the right") }
        if [9, 12].contains(screen), app.buttons["الإعدادات"].exists, app.buttons["الإعدادات"].frame.midX > window.midX { problems.append("the tabs still run from left to right") }
        try app.performAccessibilityAudit(for: .textClipped) { issue in
            problems.append("cut off: \(issue.element?.label ?? "no element")")
            return true
        }
        return problems.map { "AUDIT screen \(screen): " + $0.replacingOccurrences(of: "\n", with: " ") }
    }

    private func arabic(_ name: String, _ screens: [Int], _ extra: [String]) async throws {
        var problems: [String] = []
        for screen in screens {
            try await open(screen, extra)
            keep(String(format: "\(name)-%02d", screen))
            problems += try arabicProblems(screen)
        }
        print(problems.joined(separator: "\n"))
        XCTAssertEqual(problems.count, 0, "the list is above, each line starts with AUDIT")
    }

    func testArabicFirstHalf() async throws { try await arabic("ar", Array(Self.screens.prefix(13)), Self.saudi) }
    func testArabicSecondHalf() async throws { try await arabic("ar", Array(Self.screens.dropFirst(13)), Self.saudi) }
    func testArabicInTheEmirates() async throws { try await arabic("ar-AE", Self.mainScreens, ["-AppleLanguages", "(ar)", "-AppleLocale", "ar_AE"]) }

    func testArabicWithTheLargestText() async throws {
        for screen in Self.mainScreens {
            try await open(screen, Self.saudi + ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"])
            keep(String(format: "ar-large-%02d", screen))
        }
    }

    /// The plan is bought in Arabic, then the pages behind the settings, with dates in the Islamic calendar.
    @MainActor
    func testArabicPlanAndSettings() async throws {
        try await open(17, Self.saudi)
        let buy = app.buttons["buy"]
        XCTAssertTrue(buy.waitForExistence(timeout: 20))
        XCTAssertTrue(buy.label.hasPrefix("الاشتراك مقابل"), buy.label)
        buy.tap()
        XCTAssertTrue(buy.waitForNonExistence(timeout: 20))
        keep("ar-bought")
        for screen in [18, 25] { try await open(screen, Self.saudi); try await Task.sleep(for: .seconds(1)); keep("ar-paid-\(screen)") }
        try await open(20, ["-AppleLanguages", "(ar)", "-AppleLocale", "ar_SA@calendar=islamic-umalqura"])
        try await Task.sleep(for: .seconds(1))
        keep("ar-paid-20")
        app.swipeUp()
        keep("ar-settings-end")
        tap("حذف السجل")
        try await Task.sleep(for: .seconds(1))
        keep("ar-delete")
        app.buttons["حذف"].firstMatch.tap()
        tap("الخصوصية والشروط")
        try await Task.sleep(for: .seconds(1))
        keep("ar-privacy")
        app.swipeUp()
        keep("ar-privacy-end")
    }
}
