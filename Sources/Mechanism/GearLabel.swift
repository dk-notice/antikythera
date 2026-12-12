/// What each gear's label says (step 20b, docs/features/labels.md): a modern maker's mark naming
/// the gear, its teeth and where it comes from, built from the model's own data and never typed
/// in. "e3 · 223 · Frag. A" for a gear that survives, with the fragment it is in
/// (`Evidence.fragment(ofGear:)`); "m3 · 27 · recon." for a lost gear the surviving trains need;
/// "Mercury 72 · hyp." for a hypothetical one, whose name already gives its teeth. The class is
/// the drawn part's own (`Connections`), so a label and the evidence view always agree.
public enum GearLabel {
    /// Every gear the scene draws: behind b1 (with the Moon's uneven train), in front of it, the
    /// crank's a1, the phase device's q1 and Carman & Di Cocco's three phase gears.
    public static let gears: [GearSpec] = GearSpec.back + FrontGearing.gears.map(\.spec) + [Crank.a1, FrontGearing.q1]
        + [MoonPhaseAnomaly.inputGearSpec, MoonPhaseAnomaly.pinGearSpec, MoonPhaseAnomaly.slotGearSpec]

    /// The label's texts, longest first: the full mark, then the name and teeth, then the name
    /// alone. Where a gear's face is too small for one, the next is tried (`GearLabelShape`).
    public static func texts(for gear: GearSpec) -> [String] {
        let teeth = "\(gear.teeth)"
        // "Mercury 72" and "fixed gear 51" already say their teeth.
        let nameAndTeeth = gear.label.split(separator: " ").last.map(String.init) == teeth
            ? gear.label : "\(gear.label) · \(teeth)"
        var texts = ["\(nameAndTeeth) · \(source(of: gear.label))", nameAndTeeth, gear.label]
        texts = texts.enumerated().filter { i, text in !texts[..<i].contains(text) }.map(\.element)
        return texts
    }

    /// Where the gear comes from, in a word: its fragment if it survives, else its class.
    static func source(of label: String) -> String {
        if let fragment = Evidence.fragment(ofGear: label) { return "Frag. \(fragment)" }
        return switch Connections.evidence(of: label) ?? Evidence.gear(label) {
        case .survives: "survives"
        case .reconstructed: "recon."
        case .hypothetical: "hyp."
        }
    }
}
