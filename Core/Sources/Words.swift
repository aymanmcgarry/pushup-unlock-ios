import Foundation

// Every sentence a person reads goes through Apple's translation lookup. Linux, which only runs the rules' tests, has none.
#if !canImport(Darwin)
extension String {
    typealias LocalizationValue = String
    init(localized words: String) { self = words }
}
#endif
