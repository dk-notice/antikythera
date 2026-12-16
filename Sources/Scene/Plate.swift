/// The plates that can be shown or hidden, so the gearing behind them can be seen: the front and
/// back plates, and the Circular Plate on b1's long pillars, which covers the gearing on b1 (step
/// 7d). The gears on the Circular Plate's front and its sub-plate are drawn either way. And the
/// Main Plate between b1 and the back gearing, with b1's brackets and the spacers on it (step 22):
/// hidden, it takes them with it, so b1's back and the gears in front of the plate show from the
/// back; the arbors stay.
///
/// And the front's ring display, which is not a plate but covers the gearing the same way: since
/// step 8e its rings are discs, each fixed to its tube, so hiding the front plate alone would show
/// nothing behind them (owner, 2026-12-07). Hidden, it takes with it everything that rests on the
/// discs (the stones, the Date and Sun pointers, the golden sphere and its rays, the eclipse-limit triangles),
/// so nothing is left floating; the tubes then end bare.
///
/// And the wooden case with what holds the plates in it (step 23a): the walls, the Main Plate's
/// battens, the rails behind the Parapegma Plates. The fixings on the plates themselves (the
/// Parapegma Plates' rivets, the Dial Plate's catches and their bearings) go with the front plate.
///
/// And the covers (step 23b), hidden by default, since shown they hide the dials (owner,
/// 2026-12-08): the Front Cover with its molding, and the Back Cover with its catches. The
/// slots in the case's walls the Back Cover's bolts run into stay with the case.
///
/// And the Earth's dome on the Moon phase cylinder (step 26c), which hides q1 where it comes through the cylinder's disc: shown by default, as the 2021 model has it, and switched on its own (owner,
/// 2026-12-09), not with the ring display.
///
/// And the Moon phase cylinder itself (owner, 2026-12-15), whose disc covers b0 and the phase
/// gearing: hidden, it takes its spacer and the Earth's dome, which stands on it, and leaves the
/// Moon pointer, the phase sphere with its rod or arbor, q1, b0 and Carman & Di Cocco's gears, so
/// the phase gearing can be watched turning.
public enum Plate: String, CaseIterable, Comparable, Sendable {
    case front, back, circular, display, main
    case woodenCase = "case"
    case frontCover = "front-cover", backCover = "back-cover"
    case earthDome = "dome"
    case moonCylinder = "cylinder"

    public static func < (a: Plate, b: Plate) -> Bool { a.rawValue < b.rawValue }

    /// The front and back plates, which carry the dials: the back plate since step 5b (owner, 2026-12-06), the
    /// front since step 6b put the zodiac and calendar ring on it (owner, 2026-12-06). Hidden,
    /// they show the gearing behind.
    /// The Circular Plate too, since it was drawn (owner, 2026-12-07).
    /// The ring display too, since it was made of discs (step 8e). The Main Plate too (step 22).
    /// The case too (owner, 2026-12-08, step 23a). The Earth's dome too (owner, 2026-12-09). The
    /// Moon phase cylinder too (owner, 2026-12-15).
    public static let shownByDefault: Set<Plate> = [.back, .front, .circular, .display, .main, .woodenCase, .earthDome, .moonCylinder]

    /// Every plate from the outside in, seen from the front: the order the web's Views drawer
    /// lists them in, reversed from the back (step 78; here for both apps since step 79b).
    public static let fromFront: [Plate] = [.frontCover, .woodenCase, .front, .display, .earthDome, .moonCylinder,
                                            .circular, .main, .back, .backCover]

    /// What covers the gearing on a face, with the case: from the front the dial plate, the ring
    /// display, the Moon phase cylinder with the Earth's dome, and the Circular Plate over b1's
    /// gearing; from the back only the back plate, as the back gearing sits in front of the Main
    /// Plate (step 78).
    public static func coveringGearing(seenFromBack: Bool) -> Set<Plate> {
        seenFromBack ? [.woodenCase, .back] : [.woodenCase, .front, .display, .earthDome, .moonCylinder, .circular]
    }

    /// The Layers presets (step 78): the whole machine as it opens; without the case; and the
    /// gearing, with what covers it on the face in view taken away. Each starts from the default
    /// plates, so a cover or plate switched by hand goes back to its default.
    public enum Layers: String, CaseIterable, Sendable {
        case whole, noCase = "no-case", gears

        public func plates(seenFromBack: Bool) -> Set<Plate> {
            switch self {
            case .whole: Plate.shownByDefault
            case .noCase: Plate.shownByDefault.subtracting([.woodenCase])
            case .gears: Plate.shownByDefault.subtracting(Plate.coveringGearing(seenFromBack: seenFromBack))
            }
        }
    }

    /// Its name in the View menu and the Settings panel.
    public var label: String {
        switch self {
        case .front: "Front plate"
        case .back: "Back plate"
        case .circular: "Circular Plate"
        case .display: "Ring display"
        case .main: "Main Plate"
        case .woodenCase: "Case"
        case .frontCover: "Front Cover"
        case .backCover: "Back Cover"
        case .earthDome: "Earth's dome"
        case .moonCylinder: "Moon phase cylinder"
        }
    }

    /// A list such as `front,back,circular,display,main,case`, or `none`; nil if a name is unknown.
    public static func set(from text: String) -> Set<Plate>? {
        if text == "none" { return [] }
        let plates = text.split(separator: ",", omittingEmptySubsequences: false).map { Plate(rawValue: String($0)) }
        guard !plates.isEmpty, plates.allSatisfy({ $0 != nil }) else { return nil }
        return Set(plates.compactMap { $0 })
    }

    /// The names `set(from:)` takes, for a refusal's message: from the cases, so a new plate is
    /// never left out of it (step 24).
    public static var names: String {
        let all = allCases.map(\.rawValue)
        return all.dropLast().joined(separator: ", ") + " and " + all.last! + ", or none"
    }

    /// The usage line's list, `front,back,…|none`: from the cases, as `names` is, so no usage text
    /// leaves a plate out (step 55: the dome was left out of some).
    public static var usageList: String { allCases.map(\.rawValue).joined(separator: ",") + "|none" }

    /// The set written as `set(from:)` reads it.
    public static func text(_ plates: Set<Plate>) -> String {
        plates.isEmpty ? "none" : plates.sorted().map(\.rawValue).joined(separator: ",")
    }
}
