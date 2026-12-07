/// The plates that can be shown or hidden, so the gearing behind them can be seen.
enum Plate: String, CaseIterable, Comparable {
    case front, back

    static func < (a: Plate, b: Plate) -> Bool { a.rawValue < b.rawValue }

    /// Hidden until steps 5 and 6 put dials on them: blank plates would only hide the gearing
    /// (owner, 2026-12-06).
    static let shownByDefault: Set<Plate> = []

    /// A list such as `front,back`, or `none`; nil if a name is unknown.
    static func set(from text: String) -> Set<Plate>? {
        if text == "none" { return [] }
        let plates = text.split(separator: ",", omittingEmptySubsequences: false).map { Plate(rawValue: String($0)) }
        guard !plates.isEmpty, plates.allSatisfy({ $0 != nil }) else { return nil }
        return Set(plates.compactMap { $0 })
    }

    /// The set written as `set(from:)` reads it.
    static func text(_ plates: Set<Plate>) -> String {
        plates.isEmpty ? "none" : plates.sorted().map(\.rawValue).joined(separator: ",")
    }
}
