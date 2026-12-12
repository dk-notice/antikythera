/// One gear's published dimensions. Millimeters; teeth are counted around the whole wheel.
public struct GearSpec: Sendable, Equatable {
    /// A round hole in a spoke, where an arbor turns.
    public struct Bearing: Sendable, Equatable {
        /// Which spoke, counted clockwise seen from the front from the first.
        public let spoke: Int
        /// The center's distance from the gear's axis.
        public let radius: Double
        /// How wide the hole is.
        public let diameter: Double
    }

    /// The ring Spoke C's hole in b1 sits in, "a bearing set into the spoke": 18.1 mm across, not
    /// visible from the front, going "right through the rest of the spoke from 0.6 mm below the
    /// surface to the back" [FJ2012 §2.6]. Wider than the 15.0 mm spoke, so it stands out past
    /// both its sides (step 36). Spoke B's bearing, 9.7 mm outside, lies within its spoke.
    public static let spokeCRing = (diameter: 18.1, belowFront: 0.6)  // [FJ2012 §2.6]

    /// A flat patch on a spoke: `width` across the spoke, `length` along it, centered `radius`
    /// from the axis, standing `height` proud of the gear's front face, or sunk into it where
    /// negative.
    public struct SpokeFlat: Sendable, Equatable {
        public let spoke: Int
        public let radius: Double
        public let width: Double
        public let length: Double
        public let height: Double
    }

    /// The 2021 label [F2021-SI Table S8]: a letter for the arbor, a number for the place on it.
    /// The hypothetical Callippic output gear is "Callippic 60", never "q1" (docs/research.md,
    /// "Pitfalls for the code").
    public let label: String
    public let teeth: Int
    public let module: Double
    public let pitchRadius: Double
    public let tipRadius: Double
    public let rootRadius: Double
    public let thickness: Double
    /// Whether the gear is lost (none survives), so its size is chosen. Not its evidence class:
    /// m3, n1 and n3 are lost but reconstructed, forced by the surviving trains (`Evidence.gear`).
    public let isLost: Bool
    /// Spokes joining the rim to the hub; 0 for a solid disc. Only b1 has any: no paper gives
    /// another gear spokes, and e3, the largest of the others, is a whole disc on Fragment A's
    /// CT [PAK2018] (step 34).
    public let spokes: Int
    /// Where the first spoke points with the gear unturned: radians clockwise from 12 o'clock
    /// seen from the front. The others follow clockwise, evenly spaced.
    public let firstSpoke: Double
    /// How wide each spoke is, in the spokes' order from `firstSpoke` (empty where there are
    /// none), and where the rim begins inside the teeth (b1's spoked rim, e4's ring; nil where
    /// unmeasured or solid).
    public let spokeWidths: [Double]
    /// Spoke `k`'s width (0 is A).
    public func spokeWidth(_ k: Int) -> Double { spokeWidths[k] }
    public let rimInnerRadius: Double?
    public let bearings: [Bearing]
    public let flats: [SpokeFlat]

    public init(label: String, teeth: Int, module: Double, pitchRadius: Double, tipRadius: Double,
                rootRadius: Double, thickness: Double, isLost: Bool = false, spokes: Int = 0,
                firstSpoke: Double = 0, spokeWidths: [Double] = [], rimInnerRadius: Double? = nil,
                bearings: [Bearing] = [], flats: [SpokeFlat] = []) {
        self.label = label
        self.teeth = teeth
        self.module = module
        self.pitchRadius = pitchRadius
        self.tipRadius = tipRadius
        self.rootRadius = rootRadius
        self.thickness = thickness
        self.isLost = isLost
        self.spokes = spokes
        self.firstSpoke = firstSpoke
        self.spokeWidths = spokeWidths
        self.rimInnerRadius = rimInnerRadius
        self.bearings = bearings
        self.flats = flats
    }

    /// A surviving gear by its measures on the CT, as [F2021-SI Table S8] lists them unless its
    /// line names another source: teeth, outer (tip), inner (root) and pitch radius, thickness,
    /// module.
    static func measured(_ label: String, _ teeth: Int, tip: Double, root: Double, pitch: Double,
                         thickness: Double, module: Double, rimInner: Double? = nil) -> GearSpec {
        GearSpec(label: label, teeth: teeth, module: module, pitchRadius: pitch, tipRadius: tip,
                 rootRadius: root, thickness: thickness, rimInnerRadius: rimInner)
    }

    /// A lost gear, hypothetical or reconstructed: its pitch radius is chosen (usually so a center distance closes, as
    /// the 2021 authors choose theirs [F2021-SI p.25]), its teeth reach one module either side of
    /// the pitch circle, about as on the surviving gears, and it is 1.3 mm thick, their average
    /// [FJ2012]. Every number but the teeth is chosen: not published (step 3a).
    /// `tip` replaces the tip circle where the gear it meshes has shallow teeth (step 4a).
    static func hypothetical(_ label: String, _ teeth: Int, pitch: Double, tip: Double? = nil) -> GearSpec {
        let module = 2 * pitch / Double(teeth)
        return GearSpec(label: label, teeth: teeth, module: module, pitchRadius: pitch,
                        tipRadius: tip ?? pitch + module, rootRadius: pitch - module, thickness: 1.3,  // chosen (step 3a); [FJ2012] mean thickness
                        isLost: true)
    }

    /// The main drive wheel: turned by the crank through the contrate gear a1, once per year.
    /// Teeth and sizes [F2021-SI Table S8, p.23]. Its four spokes A, B, C, D stand at 1, 4, 7 and
    /// 10 o'clock in Fragment A [F2021-SI §5.1, Fig. S9], and unturned b1 is taken that way;
    /// `MainDrive.turnsAtEpoch` turns it from there so the Date pointer reads the mean Sun. Spokes
    /// B and C have round holes 27.0 and 25.6 mm from the axis [F2021-SI Fig. S12], 6.6 and 4.3 mm
    /// across [FJ2012 §2.6: Spoke B's "inner diameter", inside a ring 9.7 mm across; Spoke C's
    /// "central hole", inside a ring 18.1 mm across set into the spoke; Spoke B's ring isn't drawn, Spoke C's where it stands out past the spoke (`spokeCRing`)]. Spokes A and C are
    /// 15.0 mm wide [FJ2012 §2.6]; B and D, at 4 and 10 o'clock, 17.3 [P1974 p.28], which this
    /// project's CT reading supports for D (15.8 to 16.8 mm; B too corroded to read: step 51;
    /// until step 52 all four were 15.0). Price has A and C 15.6, which FJ2012 outranks. The rim begins 56.0 mm from the axis, by FJ2012's measure of Spoke C's
    /// raised flat: "the full width of the spoke", 17.8 mm from 38.2 mm out "to the circumference
    /// ring" [FJ2012 §2.6]; the 2021 papers give no rim radius. The flats themselves (`flats`) are
    /// drawn to the 2021 measures, which differ: Spoke A's depressed flat, where Mercury's fixed
    /// arbor stands, and Spoke C's raised flat, 14.2 × 12.0 mm centered 46.2 mm out, where the
    /// bracket for Venus's long arbor is riveted [F2021-SI Fig. S12a, c; §5.4, §6.2.8].
    public static let b1 = GearSpec(
        label: "b1", teeth: 223, module: 0.578, pitchRadius: 64.4, tipRadius: 65.0, rootRadius: 63.8,
        thickness: 2.7, spokes: 4, firstSpoke: Double.pi / 6,                     // [F2021-SI Table S8, §5.1]
        spokeWidths: [15.0, 17.3, 15.0, 17.3],                                     // A, C [FJ2012 §2.6]; B, D [P1974 p.28]
        rimInnerRadius: 38.2 + 17.8,                                               // [FJ2012 §2.6]
        bearings: [Bearing(spoke: 1, radius: 27.0, diameter: 6.6),                 // [F2021-SI Fig. S12b; FJ2012 §2.6]
                   Bearing(spoke: 2, radius: 25.6, diameter: 4.3)],                // [F2021-SI Fig. S12c; FJ2012 §2.6]
        flats: [SpokeFlat(spoke: 0, radius: 31.6, width: 10.5, length: 10.3, height: -1.1),   // [F2021-SI Fig. S12a]
                SpokeFlat(spoke: 2, radius: 46.2, width: 14.2, length: 12.0, height: 1.1)])   // [F2021-SI Fig. S12c]

    /// Every gear behind b1 that drives the back dials and the Moon, b1 first: the surviving ones
    /// as measured on the CT [F2021-SI Table S8, p.23] (f1's two radii read the other way round:
    /// its line below says why), the hypothetical ones of the 2008 gearing
    /// [F2008-SI Fig. 14] sized in step 3a so their center distances close (docs/features/layout.md).
    public static let back: [GearSpec] = [
        b1,
        .measured("b2", 64, tip: 15.7, root: 15.0, pitch: 15.3, thickness: 2.3, module: 0.479),   // [F2021-SI Table S8]
        .measured("b3", 32, tip: 9.2, root: 8.3, pitch: 8.7, thickness: 1.3, module: 0.546),      // [F2021-SI Table S8]
        .measured("c1", 38, tip: 10.3, root: 9.4, pitch: 9.8, thickness: 1.5, module: 0.517),     // [F2021-SI Table S8]
        .measured("c2", 48, tip: 11.0, root: 10.5, pitch: 10.7, thickness: 1.3, module: 0.447),   // [F2021-SI Table S8]
        .measured("d1", 24, tip: 5.8, root: 5.1, pitch: 5.4, thickness: 2.4, module: 0.452),      // [F2021-SI Table S8]
        .measured("d2", 127, tip: 31.7, root: 30.6, pitch: 31.2, thickness: 1.3, module: 0.491),  // [F2021-SI Table S8]
        .measured("e1", 32, tip: 9.7, root: 8.6, pitch: 9.2, thickness: 1.3, module: 0.572),      // [F2021-SI Table S8]
        .measured("e2", 32, tip: 7.8, root: 7.1, pitch: 7.4, thickness: 1.0, module: 0.465),      // [F2021-SI Table S8]
        .measured("e3", 223, tip: 52.4, root: 51.5, pitch: 51.9, thickness: 1.4, module: 0.466),  // [F2021-SI Table S8]
        // e4 is a toothed ring, not a disc: on Fragment A's CT its inner edge is a circle round
        // e, 40.2 to 41.1 mm out (40.2 by the scan's scale; 41.1 as 8.0 mm inside the published
        // roots), over the 115° read. Drawn at 40.65, between the two. k2, which reaches 41.1
        // mm from e, stands just behind the ring, as on the CT (step 47); from step 34 to then
        // the ring was eased to 41.4 so k2 turned clear of it.
        .measured("e4", 188, tip: 49.9, root: 49.1, pitch: 49.5, thickness: 1.5, module: 0.526,   // [F2021-SI Table S8]
                  rimInner: 40.65),                                                                // measured on the CT [PAK2018] (step 34)
        .measured("e5", 50, tip: 13.1, root: 12.2, pitch: 12.6, thickness: 0.5, module: 0.505),   // [F2021-SI Table S8]
        .measured("e6", 50, tip: 13.9, root: 12.9, pitch: 13.4, thickness: 0.6, module: 0.536),   // [F2021-SI Table S8]
        // Table S8 prints f1's outer radius as 12.9 and its inner as 13.6, the outer the smaller:
        // the two are read the other way round, tips 13.6 and roots 12.9, which the table's own
        // pitch 13.2 and module 0.499 fit. On Fragment A's CT f1's tips are 13.5 to 13.8 mm out
        // and e and f 62.3 mm apart (49.5 + 13.2 = 62.7) [PAK2018]. Step 31 drew the 2006 table's
        // larger size (tips 14.6 [F2006-SN Notes 3, p.14]) before the CT was read for it
        // (owner, 2026-12-11; step 34).
        .measured("f1", 53, tip: 13.6, root: 12.9, pitch: 13.2, thickness: 1.3, module: 0.499),   // [F2021-SI Table S8], outer and inner swapped
        .measured("f2", 30, tip: 8.2, root: 7.4, pitch: 7.8, thickness: 1.2, module: 0.522),      // [F2021-SI Table S8]
        .measured("g1", 54, tip: 14.4, root: 13.4, pitch: 13.9, thickness: 1.5, module: 0.513),   // [F2021-SI Table S8]
        .measured("g2", 20, tip: 4.9, root: 4.1, pitch: 4.5, thickness: 1.6, module: 0.451),      // [F2021-SI Table S8]
        .measured("h1", 60, tip: 13.7, root: 13.0, pitch: 13.4, thickness: 1.0, module: 0.445),   // [F2021-SI Table S8]
        .measured("h2", 15, tip: 3.8, root: 3.0, pitch: 3.4, thickness: 1.4, module: 0.454),      // [F2021-SI Table S8]
        .measured("i1", 60, tip: 13.2, root: 12.6, pitch: 12.9, thickness: 1.2, module: 0.429),   // [F2021-SI Table S8]
        .measured("k1", 50, tip: 13.3, root: 12.6, pitch: 13.0, thickness: 0.6, module: 0.519),   // [F2021-SI Table S8]
        .measured("k2", 50, tip: 14.0, root: 13.1, pitch: 13.5, thickness: 0.5, module: 0.541),   // [F2021-SI Table S8]
        .measured("l1", 38, tip: 9.0, root: 8.3, pitch: 8.6, thickness: 1.5, module: 0.455),      // [F2021-SI Table S8]
        .measured("l2", 53, tip: 13.3, root: 12.5, pitch: 12.9, thickness: 1.5, module: 0.487),   // [F2021-SI Table S8]
        .measured("m1", 96, tip: 24.7, root: 23.6, pitch: 24.1, thickness: 2.0, module: 0.503),   // [F2021-SI Table S8]
        .measured("m2", 15, tip: 4.0, root: 3.7, pitch: 3.9, thickness: 1.8, module: 0.514),      // [F2021-SI Table S8]
        .measured("o1", 60, tip: 12.8, root: 12.2, pitch: 12.5, thickness: 1.1, module: 0.417),   // [F2021-SI Table S8]
        // m3 drives e3: the same tooth size as e3 (module 0.466), as the 2008 authors size n3 to
        // match o1 [F2008-SI p.22].
        .hypothetical("m3", 27, pitch: 27 * 0.466 / 2),                                            // chosen: e3's module (step 3a)
        // n1 closes b–m–n: the axes b, m and n lie on one line, b to m 47 mm and b to n 65 mm
        // [IAM2016 §1.5], less m2's pitch radius (3.9 [F2021-SI Table S8]) and the mesh allowance.
        // m2's measured teeth are shallow (root 3.7, tip 4.0 [F2021-SI Table S8]), so n1's teeth
        // stop 0.1 mm short of m2's root circle rather than reaching a full module out: with n and
        // m 18 mm apart a module would cut into m2 (BackGearMeshTests catches it).
        .hypothetical("n1", 53, pitch: 65 - 47 - 3.9 - BackLayout.meshAllowance,
                      tip: 65 - 47 - 3.7 - 0.1),                                                   // chosen to close [IAM2016 §1.5] (step 3a); tip chosen (step 4a)
        .hypothetical("n2", 15, pitch: 15 * 0.5 / 2),                                              // chosen: module 0.5 (step 3a)
        // n3 meshes o1 with axes n and o 24.4 mm apart [F2008-SI p.22]; the 2008 authors note it
        // "might have been made slightly smaller to avoid binding": the mesh allowance.
        .hypothetical("n3", 57, pitch: 24.4 - 12.5 - BackLayout.meshAllowance),                   // chosen to close [F2008-SI p.22] (step 3a)
        .hypothetical("p1", 60, pitch: 60 * 0.5 / 2),                                              // chosen: module 0.5 (step 3a)
        .hypothetical("p2", 12, pitch: 12 * 0.5 / 2),                                              // chosen: module 0.5 (step 3a)
        .hypothetical("Callippic 60", 60, pitch: 60 * 0.5 / 2),                                       // chosen: module 0.5 (step 3a)
    ]

    /// The back gear with this label, if there is one.
    public static func back(_ label: String) -> GearSpec? {
        back.first { $0.label == label }
    }
}
