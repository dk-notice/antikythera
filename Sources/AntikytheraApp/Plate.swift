/// The plates that can be shown or hidden, so the gearing behind them can be seen: the front and
/// back plates, and the Circular Plate on b1's long pillars, which covers the gearing on b1 (step
/// 7d). The gears on the Circular Plate's front and its sub-plate are drawn either way.
enum Plate: String, CaseIterable, Comparable {
    case front, back, circular

    static func < (a: Plate, b: Plate) -> Bool { a.rawValue < b.rawValue }

    /// The front and back plates, which carry the dials: the back plate since step 5b (owner, 2026-12-06), the
    /// front since step 6b put the zodiac and calendar ring on it (owner, 2026-12-06). Hidden,
    /// they show the gearing behind.
    /// The Circular Plate too, since it was drawn (owner, 2026-12-07).
    static let shownByDefault: Set<Plate> = [.back, .front, .circular]

    /// A list such as `front,back,circular`, or `none`; nil if a name is unknown.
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
