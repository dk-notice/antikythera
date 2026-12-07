/// The gearing on b1's front face, as the 2021 model has it: between b1 and the Strap [F2021-SI
/// §6.2.5–6.2.8, Fig. S21] the mean Sun's bar and the gear b0 it carries to the Moon's phase
/// device, the Dragon Hand's train, and Mercury's and Venus's (step 7c,
/// docs/features/front-gearing.md); on the Circular Plate [F2021-SI §6.3, Fig. S23] the true Sun's
/// (step 7d, docs/features/circular-plate.md). Every gear here but r1 (Venus's 63, which survives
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

        /// Whether the gear turns on the Circular Plate, which the long pillars carry round with b1,
        /// rather than between b1 and the Strap.
        public var isOnCircularPlate: Bool { self == .trueSun }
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
    static let fixed51 = GearSpec.hypothetical("51", 51, pitch: 51 * 0.53 / 2)  // [F2021-SI p.36]
    /// 72's pitch radius closes 51 ~ 72 at Spoke A's flat, 31.6 mm out [F2021-SI p.37]. The paper
    /// leaves 0.1 mm between the pitch circles; with the two modules unequal (0.53 and about 0.5)
    /// and teeth a module deep, the teeth then cross (`FrontGearMeshTests`), so the 0.25 mm
    /// allowance of every other mesh is used: module 0.495 rather than about 0.500.
    static let mercury72 = GearSpec.hypothetical("mercury 72", 72, pitch: 31.6 - 51 * 0.53 / 2 - BackLayout.meshAllowance)  // [F2021-SI p.37]; allowance chosen (step 7c)
    /// The rest of Mercury's train: module 0.5, the "standard module" [F2021-SI p.37] (chosen).
    static let mercury89 = GearSpec.hypothetical("mercury 89", 89, pitch: 89 * 0.5 / 2)  // chosen: module 0.5 (step 7c)
    static let mercury40 = GearSpec.hypothetical("mercury 40", 40, pitch: 40 * 0.5 / 2)  // chosen: module 0.5 (step 7c)
    static let mercury20 = GearSpec.hypothetical("mercury 20", 20, pitch: 20 * 0.5 / 2)  // chosen: module 0.5 (step 7c)
    /// 44 at module 0.54 reaches Spoke C's bearing from 51 [F2021-SI p.36]; 34 and 26 take r1's
    /// module, 0.521 [F2021-SI p.36].
    static let venus44 = GearSpec.hypothetical("venus 44", 44, pitch: 44 * 0.54 / 2)    // [F2021-SI p.36]
    static let venus34 = GearSpec.hypothetical("venus 34", 34, pitch: 34 * 0.521 / 2)   // [F2021-SI p.36]
    static let venus26 = GearSpec.hypothetical("venus 26", 26, pitch: 26 * 0.521 / 2)   // [F2021-SI p.36]
    /// Fragment D's 63, Venus's pin gear [F2021-SI Table S8, §5.4].
    static let r1 = GearSpec.measured("r1", 63, tip: 16.9, root: 15.9, pitch: 16.4, thickness: 1.6, module: 0.521)  // [F2021-SI Table S8]
    /// The nodes' train, its modules adjusted so 62 + 64 turn in Spoke B's bearing at 27.0 mm and
    /// 48 comes back to the center [F2021-SI p.25].
    static let nodes49 = GearSpec.hypothetical("nodes 49", 49, pitch: 49 * 0.482 / 2)  // [F2021-SI p.25]
    static let nodes62 = GearSpec.hypothetical("nodes 62", 62, pitch: 62 * 0.482 / 2)  // [F2021-SI p.25]
    static let nodes64 = GearSpec.hypothetical("nodes 64", 64, pitch: 64 * 0.478 / 2)  // [F2021-SI p.25]
    static let nodes48 = GearSpec.hypothetical("nodes 48", 48, pitch: 48 * 0.478 / 2)  // [F2021-SI p.25]
    /// b0, on the mean Sun's tube, the input to the phase device: 20 teeth to match the crown gear
    /// q1 it turns [F2021-SI §6.2.6]. Its size is chosen to fit under the Moon pointer.
    static let b0 = GearSpec.hypothetical("b0", 20, pitch: bevelPitch)  // [F2021-SI §6.2.6]; size chosen (step 7c)
    /// q1, the phase device's crown gear: 20 teeth [F2021-SI Table S8], set in the Moon pointer
    /// with its axle along it and its teeth facing the center [W2006; F2021-SI §6.2.4]. Its
    /// size isn't published (Table S8 gives none for a contrate gear): b0's, so they mesh.
    public static let q1 = GearSpec(label: "q1", teeth: 20, module: 2 * bevelPitch / 20, pitchRadius: bevelPitch,
                                    tipRadius: bevelPitch + 2 * bevelPitch / 20, rootRadius: bevelPitch - 2 * bevelPitch / 20,
                                    thickness: 0.8)  // teeth [F2021-SI Table S8]; sizes chosen (step 7c)
    /// The Circular Plate's gears in front of it [F2021 Fig. 6a]: the fixed 56 at the center, riveted
    /// to the sub-plate; the 52, shared by the true Sun and Saturn; the true Sun's 56. No module is
    /// published: all three measure about 0.5 on F2021 Fig. 6a (tip radii 14.2, 12.8 and about
    /// 14 mm on a 130 mm plate), the "standard module" [F2021-SI p.37].
    static let fixed56 = GearSpec.hypothetical("fixed 56", 56, pitch: 56 * 0.5 / 2)          // measured on [F2021 Fig. 6a] (step 7d)
    static let shared52 = GearSpec.hypothetical("52", 52, pitch: 52 * 0.5 / 2)               // measured on [F2021 Fig. 6a] (step 7d)
    static let trueSun56 = GearSpec.hypothetical("true sun 56", 56, pitch: 56 * 0.5 / 2)     // measured on [F2021 Fig. 6a] (step 7d)

    /// b0's and q1's pitch radius: as large as fits under the Moon pointer (`FrontGearLayout`).
    static let bevelPitch = 2.9  // chosen: not published (step 7c)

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
    ]

    /// The gears that stand still: each fixed gear at the center.
    public static let fixedGears = ["51", "nodes 49", "fixed 56"]

    /// The gear with this label.
    public static func gear(_ label: String) -> Gear {
        guard let gear = gears.first(where: { $0.spec.label == label }) else { preconditionFailure("FrontGearing: no gear \(label)") }
        return gear
    }

    /// Two gears that mesh, the first driving the second (the fixed gears drive, relative to b1).
    public static let meshes: [(driver: String, driven: String)] = [
        ("51", "mercury 72"), ("mercury 89", "mercury 40"), ("mercury 40", "mercury 20"),
        ("51", "venus 44"), ("venus 34", "venus 26"), ("venus 26", "r1"),
        ("nodes 49", "nodes 62"), ("nodes 64", "nodes 48"),
        ("fixed 56", "52"), ("52", "true sun 56"),
    ]  // [F2021-SI Figs. S21, S23]

    /// Each inferior planet's pin gear, whose pin its follower tracks.
    public static func pinGear(_ planet: Planet.Name) -> String? {
        switch planet {
        case .mercury: "mercury 20"
        case .venus: "r1"
        case .mars, .jupiter, .saturn: nil
        }
    }
}
