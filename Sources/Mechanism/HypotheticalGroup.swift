/// The short names an export's credit line gives the hypothetical parts it shows (step 56):
/// "Hypothetical: planets, Dragon Hand, Callippic dial". Every hypothetical entry in `Connections`
/// carries one, so the line is built from the same data that colors the parts pale, and a new
/// hypothetical part can't be left out of it (`ReconstructionCreditTests`). Five broad groups, so a
/// default picture's line stays short (recommended, owner OK'd, 2026-12-13), and a sixth for the
/// alternative Moon phase gearing, drawn only when chosen.
///
/// The cases are in the order the line names them: the biggest and best-known first.
public enum HypotheticalGroup: String, Sendable, CaseIterable, Comparable {
    /// The planets', the true Sun's and the mean Sun's gearing on b1 and the Circular Plate, the
    /// planet rings, stones and synodic scales, and the true Sun's ring and pointer with its
    /// golden sphere, rays and eclipse limits (the Sun was one of the seven planets to the Greeks).
    case planets = "planets"
    /// The Dragon Hand and the nodes' train that turns it.
    case dragonHand = "Dragon Hand"
    /// The Callippic dial's scale and pointer, and the gears and arbors that turn it.
    case callippic = "Callippic dial"
    /// The crank's knob.
    case crankKnob = "crank knob"
    /// The small additions on the front display: the Earth's dome, the rod across the Moon phase
    /// cylinder, the 354-day ring's lunar-day pointer.
    case dialDetails = "dial details"
    /// Carman & Di Cocco's pin-and-slot phase gears [CDC2016], drawn only when chosen.
    case phaseGears = "pin-and-slot phase gears"

    public static func < (a: HypotheticalGroup, b: HypotheticalGroup) -> Bool {
        allCases.firstIndex(of: a)! < allCases.firstIndex(of: b)!
    }

    /// The group of a hypothetical part that isn't a gear, by its kind; the nodes' tube and arbor
    /// are `frontGearing` by kind but belong with the Dragon Hand, so `name` decides those.
    static func of(_ kind: Evidence.Part, named name: String) -> HypotheticalGroup? {
        switch kind {
        case .frontGearing: name.hasPrefix("Nodes ") ? .dragonHand : .planets
        case .planetRing, .trueSun: .planets
        case .dragonHand: .dragonHand
        case .callippicScale, .callippicPointer, .callippicArbor: .callippic
        case .crankKnob: .crankKnob
        case .earthDome, .phaseRod, .lunarDayPointer: .dialDetails
        case .phaseAnomaly: .phaseGears
        default: nil
        }
    }

    /// The group of a hypothetical gear: the back's are the Callippic train's (n2, p1, p2 and the
    /// dial's own gear); on the front, the nodes' train is the Dragon Hand's and the rest the
    /// planets'. Carman & Di Cocco's gears are given theirs where they are listed.
    static func ofGear(_ label: String) -> HypotheticalGroup {
        if BackGearing.all.contains(where: { $0.labels.contains(label) }) { return .callippic }
        if FrontGearing.gears.contains(where: { $0.spec.label == label && $0.group == .nodes }) { return .dragonHand }
        return .planets
    }
}
