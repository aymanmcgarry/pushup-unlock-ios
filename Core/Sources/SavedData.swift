import Foundation

/// Everything kept on the phone is saved with a version number, so an update always knows what it is reading.
/// To change what is saved: raise `version`, teach `SavedData.read` the old shape, and keep the old samples in SavedDataTests.
struct SavedData<Value: Codable>: Codable {
    var version = SavedDataVersion.now
    var value: Value

    static func write(_ value: Value) -> Data? { try? JSONEncoder().encode(SavedData(value: value)) }
    static func read(_ data: Data) -> Value? { try? JSONDecoder().decode(SavedData.self, from: data).value }
}

enum SavedDataVersion { static let now = 1 }

extension KeyedDecodingContainer {
    /// A piece that is missing or unreadable gets its starting value. Without this, one new setting in an update would erase all the others.
    func piece<Piece: Decodable>(_ key: Key, or start: Piece) -> Piece { (try? decodeIfPresent(Piece.self, forKey: key)) ?? start }
}

/// A set that was left halfway: a phone call, a closed app, the X. Coming back within ten minutes goes on from there.
struct HalfSet: Codable, Equatable {
    var move: Move
    var count: Int
    var at: Date

    static let keptFor: TimeInterval = 10 * 60

    /// Where a new set of this move starts. At least one repetition is always left to do.
    func start(for move: Move, goal: Int, now: Date) -> Int {
        let age = now.timeIntervalSince(at)
        return move == self.move && age >= 0 && age < Self.keptFor ? min(count, goal - 1) : 0
    }
}
