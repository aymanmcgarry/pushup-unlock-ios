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
}
