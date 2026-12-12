/// The gearing on b1's front face, as the 2021 model has it: between b1 and the Strap [F2021-SI
/// §6.2.5–6.2.8, Fig. S21] the mean Sun's bar and the gear b0 it carries to the Moon's phase
/// device, the Dragon Hand's train, and Mercury's and Venus's (step 7c,
/// docs/features/front-gearing.md); on the Circular Plate [F2021-SI §6.3, Fig. S23] the true Sun's
/// (step 7d) and Mars's, Jupiter's and Saturn's (step 7e, docs/features/circular-plate.md). Every gear here but r1 (Venus's 63, which survives
/// in Fragment D) and q1 (the phase device's crown gear, in Fragment C) is hypothetical.
///
/// The trains ride on b1: each starts from a gear fixed at the center (51 for both planets, 49 for
/// the nodes), and a gear carried round it by b1 turns on its own arbor against it. A gear's
/// turns relative to b1, for one turn of b1, follow from the teeth alone [F2021-SI §4.1.3]: the
/// fixed gear goes back one turn relative to b1, and each mesh multiplies by −(driver / driven).
/// The outputs (`Planet.Train`, `DragonHand`) use the same teeth, so the drawn gears and the
/// dials can't disagree (`FrontGearingTests`).
public enum FrontGearing {
    /// Which part of the gearing a gear belongs to, so it is drawn only when that part is fitted.
    public enum Group: Sendable, Equatable {
        /// The mean Sun's b0, drawn with the 2021 two-gear phase device.
        case meanSun
        /// The Dragon Hand's train, drawn when the hand is fitted.
        case nodes
        /// Mercury's and Venus's trains, always drawn.
        case planets
        /// The true Sun's train on the Circular Plate, with the fixed 56 at its center, always drawn.
        case trueSun
        /// Mars's, Jupiter's and Saturn's trains on the Circular Plate, always drawn.
        case superiorPlanets

        /// Whether the gear turns on the Circular Plate, which the long pillars carry round with b1,
        /// rather than between b1 and the Strap.
        public var isOnCircularPlate: Bool { self == .trueSun || self == .superiorPlanets }
    }

    /// One gear of the front gearing.
    public struct Gear: Sendable, Equatable {
        public let spec: GearSpec
        public let group: Group
        /// Its turns relative to b1 for one turn of b1, exactly.
        public let turnsOnB1: Fraction
    }

    /// Turns relative to b1 of a gear driven through `meshes` (driver, driven teeth) from a fixed
    /// gear, which goes back one turn relative to b1: −1 times −(a/b) for each mesh.
    static func turnsOnB1(_ meshes: [(Int, Int)]) -> Fraction {
        meshes.reduce(Fraction(-1)) { $0 * Fraction(-Int128($1.0), Int128($1.1)) }
    }

    // MARK: The gears

    /// The fixed gear both planets' trains start from, module 0.53 so 44 reaches Spoke C's bearing
    /// [F2021-SI p.36].
    static let fixed51 = GearSpec.hypothetical("fixed gear 51", 51, pitch: 51 * 0.53 / 2)  // [F2021-SI p.36]
    /// 72's pitch radius closes 51 ~ 72 at Spoke A's flat, 31.6 mm out [F2021-SI p.37]. The paper
    /// leaves 0.1 mm between the pitch circles; with the two modules unequal (0.53 and about 0.5)
    /// and teeth a module deep, the teeth then cross (`FrontGearMeshTests`), so the 0.25 mm
    /// allowance of every other mesh is used: module 0.495 rather than about 0.500.
    static let mercury72 = GearSpec.hypothetical("Mercury 72", 72, pitch: 31.6 - 51 * 0.53 / 2 - BackLayout.meshAllowance)  // [F2021-SI p.37]; allowance chosen (step 7c)
    /// The rest of Mercury's train: module 0.51 (chosen; none is published for them). At the
    /// "standard module" 0.5 [F2021-SI p.37], used from step 7c, the three are 0.15 mm short of
    /// reaching from Spoke A's flat to the pin gear over Spoke B, 36.0 mm out (step 38).
    static let mercury89 = GearSpec.hypothetical("Mercury 89", 89, pitch: 89 * 0.51 / 2)  // chosen: module 0.51, so they reach from Spoke A to Spoke B (step 38)
    static let mercury40 = GearSpec.hypothetical("Mercury 40", 40, pitch: 40 * 0.51 / 2)  // chosen: module 0.51, so they reach from Spoke A to Spoke B (step 38)
    static let mercury20 = GearSpec.hypothetical("Mercury 20", 20, pitch: 20 * 0.51 / 2)  // chosen: module 0.51, so they reach from Spoke A to Spoke B (step 38)
    /// 44 at module 0.54 reaches Spoke C's bearing from 51 [F2021-SI p.36]; 34 and 26 take r1's
    /// module, 0.521 [F2021-SI p.36].
    static let venus44 = GearSpec.hypothetical("Venus 44", 44, pitch: 44 * 0.54 / 2)    // [F2021-SI p.36]
    static let venus34 = GearSpec.hypothetical("Venus 34", 34, pitch: 34 * 0.521 / 2)   // [F2021-SI p.36]
    static let venus26 = GearSpec.hypothetical("Venus 26", 26, pitch: 26 * 0.521 / 2)   // [F2021-SI p.36]
    /// Fragment D's 63, Venus's pin gear [F2021-SI Table S8, §5.4]. Table S8, from the CT, has it
    /// 1.6 thick; the parameter list [F2021-SI p.36] and [FJ2012 §3.6.2] give 1.5.
    static let r1 = GearSpec.measured("r1", 63, tip: 16.9, root: 15.9, pitch: 16.4, thickness: 1.6, module: 0.521)  // [F2021-SI Table S8]
    /// The nodes' train, its modules adjusted so 62 + 64 turn in Spoke B's bearing at 27.0 mm and
    /// 48 comes back to the center [F2021-SI p.25].
    static let nodes49 = GearSpec.hypothetical("fixed gear 49", 49, pitch: 49 * 0.482 / 2)  // [F2021-SI p.25]
    static let nodes62 = GearSpec.hypothetical("Nodes 62", 62, pitch: 62 * 0.482 / 2)  // [F2021-SI p.25]
    static let nodes64 = GearSpec.hypothetical("Nodes 64", 64, pitch: 64 * 0.478 / 2)  // [F2021-SI p.25]
    static let nodes48 = GearSpec.hypothetical("Nodes output gear 48", 48, pitch: 48 * 0.478 / 2)  // [F2021-SI p.25]
    /// b0, on the mean Sun's tube, the input to the phase device: 20 teeth to match the crown gear
    /// q1 it turns [F2021-SI §6.2.6], and q1's size, since a flat gear meshing a crown gear needs
    /// its tooth size and, with as many teeth, its radius (step 28).
    static let b0 = GearSpec.hypothetical("b0", 20, pitch: bevelPitch)  // [F2021-SI §6.2.6]; size q1's [F2006-SN Notes 3, p.14]
    /// q1, the phase device's crown gear: 20 teeth [F2021-SI Table S8], set in the Moon phase cylinder
    /// with its axle along it and its teeth facing the center [W2006; F2021-SI §6.2.4]. Its
    /// average outer radius is 5.3 ± 0.2 mm [F2006-SN Notes 3, p.14] (Table S8 gives none for a
    /// contrate gear): drawn at it, the tips at 5.3 mm (step 28).
    public static let q1 = GearSpec(label: "q1", teeth: 20, module: 2 * bevelPitch / 20, pitchRadius: bevelPitch,
                                    tipRadius: bevelPitch + 2 * bevelPitch / 20, rootRadius: bevelPitch - 2 * bevelPitch / 20,
                                    thickness: 0.8)  // teeth [F2021-SI Table S8]; radius [F2006-SN Notes 3, p.14]; thickness chosen (step 7c)
    /// The Circular Plate's gears in front of it [F2021 Fig. 6a]: the fixed 56 at the center, riveted
    /// to the sub-plate; the 52, shared by the true Sun and Saturn; the true Sun's 56. Their module is
    /// the 2021 model's "standard module" of 0.5 [F2021-SI p.37]; all three measure about that on
    /// F2021 Fig. 6a (tip radii 14.2, 12.8 and about 14 mm on a 130 mm plate).
    static let fixed56 = GearSpec.hypothetical("fixed gear 56", 56, pitch: 56 * 0.5 / 2)          // [F2021-SI p.37] "standard module"; F2021 Fig. 6a agrees (step 7d)
    static let shared52 = GearSpec.hypothetical("gear 52", 52, pitch: 52 * 0.5 / 2)               // [F2021-SI p.37] "standard module"; F2021 Fig. 6a agrees (step 7d)
    static let trueSun56 = GearSpec.hypothetical("true Sun 56", 56, pitch: 56 * 0.5 / 2)     // [F2021-SI p.37] "standard module"; F2021 Fig. 6a agrees (step 7d)

    /// The 64 that Mars and Jupiter share, in front of the plate [F2021 Fig. 6a]: the standard
    /// module 0.5 [F2021-SI p.37] (its tip radius about 16.5 mm on the figure).
    static let shared64 = GearSpec.hypothetical("gear 64", 64, pitch: 64 * 0.5 / 2)  // [F2021-SI p.37] "standard module"; F2021 Fig. 6a agrees (step 7e)

    /// Each superior planet's train behind the plate [F2021-SI Fig. S23]: the third gear on the
    /// 64's or the 52's arbor, the idler 40, the pin gear, then the slot gear and the equal output
    /// gear at the center. No module is published; [F2021-SI Fig. S23a] draws them all at about
    /// 0.5. At exactly 0.5 Saturn's slot gear reaches 0.25 mm past the plate's edge, and Mars's
    /// 38, on the 64's arbor 30.25 mm out (step 7e), overlaps Saturn's output gear, whose layer it
    /// shares (`CircularPlateLayout.pinLayer`). So Saturn's gears and Mars's small ones are a
    /// little under: the largest, in steps of 0.01, that leave every part at least 0.4 mm clear
    /// (a search, step 39; `CircularPlateLayoutTests` checks nothing touches); Saturn's 61 and 68,
    /// in one layer, touch at 0.47. Mars's slot and
    /// output gears are at 0.49 so its pin gear, out on Spoke C in a layer a1 reaches, passes
    /// inside a1's teeth by 0.45 mm (`CrankTests/a1ClearsWhatTurnsOnB1`). All are inside the
    /// surviving gears' 0.42 to 0.58 [F2021-SI Table S8]; until step 39 the layers of step 7e
    /// kept Mars's train at 0.38 and Jupiter's slot and output gears at 0.40.
    static let superiorModules: [Planet.Name: (train: Double, output: Double)] = [
        .mars: (0.48, 0.49), .jupiter: (0.50, 0.50), .saturn: (0.46, 0.46),
    ]  // chosen: not published (step 39)

    /// The gears of a superior planet's train, labelled by planet and teeth, the output gear as
    /// "output": "Mars 38", "Mars 40", "Mars 71", "Mars 80", "Mars output gear 80".
    public struct SuperiorTrain: Sendable, Equatable {
        public let planet: Planet.Name
        public let third: String, idler: String, pinGear: String, slotGear: String, output: String
        /// The gear in front of the plate whose arbor carries `third`: the 64 or the 52.
        public let second: String
    }

    public static func superiorTrain(_ planet: Planet.Name) -> SuperiorTrain {
        let train = Planet.Train.of(planet), t = train.teeth, out = train.outputTeeth[0]
        let name = planet.title
        return SuperiorTrain(planet: planet, third: "\(name) \(t[2])", idler: "\(name) \(t[3])", pinGear: "\(name) \(t[4])",
                             slotGear: "\(name) \(out)", output: "\(name) output gear \(out)", second: "gear \(t[1])")
    }

    public static let superiorPlanets: [Planet.Name] = [.mars, .jupiter, .saturn]

    /// Which superior planet's slot or output gear a label is, looked up once rather than each
    /// time a gear's angle is asked for.
    static let unevenGears: [String: Planet.Name] = Dictionary(uniqueKeysWithValues: superiorPlanets.flatMap { planet in
        [(superiorTrain(planet).slotGear, planet), (superiorTrain(planet).output, planet)]
    })

    /// The specs of one superior planet's gears behind the plate, from `Planet.Train`'s teeth.
    static func superiorSpecs(_ planet: Planet.Name) -> [GearSpec] {
        let train = Planet.Train.of(planet), labels = superiorTrain(planet), m = superiorModules[planet]!
        let out = train.outputTeeth[0]
        return [GearSpec.hypothetical(labels.third, train.teeth[2], pitch: Double(train.teeth[2]) * m.train / 2),
                GearSpec.hypothetical(labels.idler, train.teeth[3], pitch: Double(train.teeth[3]) * m.train / 2),
                GearSpec.hypothetical(labels.pinGear, train.teeth[4], pitch: Double(train.teeth[4]) * m.train / 2),
                GearSpec.hypothetical(labels.slotGear, out, pitch: Double(out) * m.output / 2),
                GearSpec.hypothetical(labels.output, out, pitch: Double(out) * m.output / 2)]  // chosen modules (step 39)
    }

    /// A superior planet's gears with their turns relative to b1. The slot gear and the output gear
    /// turn unevenly (`FrontGearAngles`): what is given for them is their mean, the pin gear's turns
    /// and the reverse.
    static func superiorGears(_ planet: Planet.Name) -> [Gear] {
        let t = Planet.Train.of(planet).teeth
        let pinGear = turnsOnB1([(t[0], t[1]), (t[2], t[3]), (t[3], t[4])])
        let turns = [turnsOnB1([(t[0], t[1])]), turnsOnB1([(t[0], t[1]), (t[2], t[3])]), pinGear, pinGear, -pinGear]
        return zip(superiorSpecs(planet), turns).map { Gear(spec: $0, group: .superiorPlanets, turnsOnB1: $1) }
    }

    /// b0's and q1's pitch radius: q1's measured outer radius, 5.3 mm, less a module (a twentieth
    /// of the diameter), so 5.3 / 1.1.
    static let bevelPitch = 5.3 / 1.1  // [F2006-SN Notes 3, p.14] (step 28)

    /// Every gear on b1's front, in the order they are drawn, with its turns relative to b1.
    public static let gears: [Gear] = [
        Gear(spec: fixed51, group: .planets, turnsOnB1: Fraction(-1)),
        Gear(spec: mercury72, group: .planets, turnsOnB1: turnsOnB1([(51, 72)])),
        Gear(spec: mercury89, group: .planets, turnsOnB1: turnsOnB1([(51, 72)])),
        Gear(spec: mercury40, group: .planets, turnsOnB1: turnsOnB1([(51, 72), (89, 40)])),
        Gear(spec: mercury20, group: .planets, turnsOnB1: turnsOnB1([(51, 72), (89, 40), (40, 20)])),
        Gear(spec: venus44, group: .planets, turnsOnB1: turnsOnB1([(51, 44)])),
        Gear(spec: venus34, group: .planets, turnsOnB1: turnsOnB1([(51, 44)])),
        Gear(spec: venus26, group: .planets, turnsOnB1: turnsOnB1([(51, 44), (34, 26)])),
        Gear(spec: r1, group: .planets, turnsOnB1: turnsOnB1([(51, 44), (34, 26), (26, 63)])),
        Gear(spec: nodes49, group: .nodes, turnsOnB1: Fraction(-1)),
        Gear(spec: nodes62, group: .nodes, turnsOnB1: turnsOnB1([(49, 62)])),
        Gear(spec: nodes64, group: .nodes, turnsOnB1: turnsOnB1([(49, 62)])),
        Gear(spec: nodes48, group: .nodes, turnsOnB1: turnsOnB1([(49, 62), (64, 48)])),
        Gear(spec: b0, group: .meanSun, turnsOnB1: Fraction(0)),
        // The Circular Plate turns with b1, so its gears' turns relative to b1 are the same as
        // relative to the plate.
        Gear(spec: fixed56, group: .trueSun, turnsOnB1: Fraction(-1)),
        Gear(spec: shared52, group: .trueSun, turnsOnB1: turnsOnB1([(56, 52)])),
        Gear(spec: trueSun56, group: .trueSun, turnsOnB1: turnsOnB1([(56, 52), (52, 56)])),
        Gear(spec: shared64, group: .superiorPlanets, turnsOnB1: turnsOnB1([(56, 64)])),
    ] + superiorPlanets.flatMap(superiorGears)

    /// The gears that stand still: each fixed gear at the center.
    public static let fixedGears = ["fixed gear 51", "fixed gear 49", "fixed gear 56"]

    /// The gear with this label.
    public static func gear(_ label: String) -> Gear {
        guard let gear = gears.first(where: { $0.spec.label == label }) else { preconditionFailure("FrontGearing: no gear \(label)") }
        return gear
    }

    /// Two gears that mesh, the first driving the second (the fixed gears drive, relative to b1).
    public static let meshes: [(driver: String, driven: String)] = [
        ("fixed gear 51", "Mercury 72"), ("Mercury 89", "Mercury 40"), ("Mercury 40", "Mercury 20"),
        ("fixed gear 51", "Venus 44"), ("Venus 34", "Venus 26"), ("Venus 26", "r1"),
        ("fixed gear 49", "Nodes 62"), ("Nodes 64", "Nodes output gear 48"),
        ("fixed gear 56", "gear 52"), ("gear 52", "true Sun 56"), ("fixed gear 56", "gear 64"),
    ] + superiorPlanets.flatMap { planet in
        let t = superiorTrain(planet)
        return [(t.third, t.idler), (t.idler, t.pinGear), (t.slotGear, t.output)]
    }  // [F2021-SI Figs. S21, S23]

    /// Each inferior planet's pin gear, whose pin its follower tracks.
    public static func pinGear(_ planet: Planet.Name) -> String? {
        switch planet {
        case .mercury: "Mercury 20"
        case .venus: "r1"
        case .mars, .jupiter, .saturn: nil
        }
    }
}
