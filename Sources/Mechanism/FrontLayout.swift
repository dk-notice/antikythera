#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The front face as numbers: the radius of every ring of the front dial, where the zodiac's 0°
/// stands on the plate, which way the Date pointer stands on b1, the pillars on b1, the Strap
/// and the Circular Plate they carry, and the front plates' outlines. Built in step 3b
/// (docs/features/layout.md). Positions are `PlanePoint`s seen from the front (CLAUDE.md,
/// "Units"); directions are degrees clockwise from 12 o'clock seen from the front.
///
/// The rings' outer part (zodiac and calendar) is measured on Fragment C: CE2019 fits four
/// circles to its X-rays at once, precise in proportion but only roughly scaled, and IAM2016
/// fits the dial's outer edge on the CT at 81 mm. The planet rings inside the zodiac are the 2021
/// model's, not physical evidence: measured on its display [F2021 Fig. 7], scaled by the same
/// 81 mm edge. On that figure the zodiac's inner edge and the zodiac–calendar boundary fall within
/// 0.15 mm of the CE2019 radii, so the two sources agree.
public enum FrontLayout {
    /// One ring of the front dial, centered on b1's axis.
    public struct Ring: Sendable, Equatable {
        public let name: String
        public let innerRadius: Double
        public let outerRadius: Double
        public let provenance: Provenance
        /// A ring with no physical evidence: the 2021 display's planet rings and the true Sun's,
        /// among the model's "hypothetical additions" [F2021-SI p.2].
        public let isHypothetical: Bool
    }

    // MARK: Zodiac and calendar, measured on Fragment C

    /// The front dial's outer edge: the calendar ring's outside, fitted on the CT of Fragment C
    /// [IAM2016 §1.5 (7)]: 81 ± 3 mm (the fit gave 80.5).
    public static let dialRadius = 81.0  // [IAM2016 §1.5 (7)]

    /// The radii CE2019 fits to Fragment C's X-rays, in its image units: the zodiac's inner edge,
    /// the zodiac–calendar boundary, the calendar's outer edge, and the circle of holes
    /// [CE2019 p.633 n.9]. Its own conversion to millimeters it calls not "terribly precise", so
    /// they are scaled here by IAM2016's outer edge.
    static let fittedInner = 32.2011, fittedMiddle = 35.6410, fittedOuter = 39.1997, fittedHoles = 36.8718  // [CE2019 p.633 n.9]
    static let scale = dialRadius / fittedOuter

    /// The zodiac's inner edge, 66.54 mm (Price had 62.5 [ECT2010 p.24]); IAM2016's cutout is
    /// 132 mm across [IAM2016 §3 (2)], 66.0, which agrees within its whole millimeters.
    public static let zodiacInner = fittedInner * scale     // [CE2019 n.9] scaled by [IAM2016 §1.5 (7)]
    /// The boundary between the zodiac and the calendar ring outside it, 73.65 mm; IAM2016's
    /// ring sinks from 146 mm across [IAM2016 §3 (2)], 73.0, which agrees within its millimeters.
    public static let calendarInner = fittedMiddle * scale  // [CE2019 n.9] scaled by [IAM2016 §1.5 (7)]
    /// The circle of holes under the calendar ring, which a pin through the ring sits in, 76.19 mm
    /// (IAM2016 fits 74.0 ± 3 [IAM2016 §1.5 (7)]).
    public static let holeCircleRadius = fittedHoles * scale  // [CE2019 n.9] scaled by [IAM2016 §1.5 (7)]

    // MARK: The planet rings, measured on the 2021 model's display

    /// The ring edges on [F2021 Fig. 7], in millimeters: measured at the dark grooves between the
    /// rings along seven directions (they agree to 2 pixels of 639), scaled so the calendar's
    /// outer edge is 81 mm, and rounded to 0.1 mm. Inside out: the central disc carrying the Moon,
    /// then the rings of Mercury, Venus, the true Sun, Mars, Jupiter, Saturn and the Date, as
    /// the cosmological order has them [F2021-SI §2.2; F2021 Fig. 7].
    static let planetRingEdges = [34.5, 38.9, 43.7, 49.9, 54.8, 59.6, 64.3]  // measured on [F2021 Fig. 7] (step 3b)

    /// Every ring of the front dial, from the center out; each ring's inside is the last one's outside.
    public static let rings: [Ring] = {
        let figure = Provenance.measured("F2021 Fig. 7, scaled by the 81 mm dial edge")
        let fragmentC = Provenance.measured("CE2019 n.9's fit to Fragment C, scaled by IAM2016 §1.5 (7)'s 81 mm edge")
        let e = planetRingEdges
        return [
            Ring(name: "moon", innerRadius: 0, outerRadius: e[0], provenance: figure, isHypothetical: false),
            Ring(name: "mercury", innerRadius: e[0], outerRadius: e[1], provenance: figure, isHypothetical: true),
            Ring(name: "venus", innerRadius: e[1], outerRadius: e[2], provenance: figure, isHypothetical: true),
            Ring(name: "sun", innerRadius: e[2], outerRadius: e[3], provenance: figure, isHypothetical: true),
            Ring(name: "mars", innerRadius: e[3], outerRadius: e[4], provenance: figure, isHypothetical: true),
            Ring(name: "jupiter", innerRadius: e[4], outerRadius: e[5], provenance: figure, isHypothetical: true),
            Ring(name: "saturn", innerRadius: e[5], outerRadius: e[6], provenance: figure, isHypothetical: true),
            Ring(name: "date", innerRadius: e[6], outerRadius: zodiacInner, provenance: figure, isHypothetical: false),
            Ring(name: "zodiac", innerRadius: zodiacInner, outerRadius: calendarInner, provenance: fragmentC, isHypothetical: false),
            Ring(name: "calendar", innerRadius: calendarInner, outerRadius: dialRadius,
                 provenance: .measured("IAM2016 §1.5 (7); inner edge as the zodiac's outer"), isHypothetical: false),
        ]
    }()

    /// The ring with this name.
    public static func ring(_ name: String) -> Ring {
        guard let ring = rings.first(where: { $0.name == name }) else {
            preconditionFailure("FrontLayout: no ring \(name)")
        }
        return ring
    }

    // MARK: The zodiac's place, and b1's against it

    /// Where 0° of longitude (the start of Krios, Aries) stands on the plate, degrees clockwise
    /// from 12 o'clock seen from the front: straight up. Measured on [F2021 Fig. 7] from the
    /// twelve sign names, whose middles fall on average 0.9° from 15°, 45°, … 345°. The signs run
    /// clockwise [F2021 Fig. 7; V2026-FCI-SM §S6.2], so Chelai and Skorpios fall at the lower left, where
    /// Fragment C, the dial's lower left corner [IAM2016 §1.5 (7)], preserves them.
    public static let zodiacZero = Fraction(0)  // [IAM2016 §3.2, §3.9]: Aries "straight upwards"; F2021 Fig. 7 agrees (step 3b)

    /// The direction on the plate of an ecliptic longitude in degrees: clockwise from 12 seen from
    /// the front, 0 ..< 360.
    public static func direction(ofLongitude degrees: Fraction) -> Fraction {
        (zodiacZero + degrees).modulo(Fraction(360))
    }

    /// The Date pointer is fixed to the Circular Plate's tube, and the plate to b1 by the long
    /// pillars, so the pointer turns with b1 and reads the mean Sun [F2021-SI p.51]. Which way it
    /// points on b1 isn't published: along Spoke A, 30° clockwise from 12 with b1 unturned
    /// (`GearSpec.b1`), since the 2021 model lines its outputs up with the spokes for calibration
    /// [F2021-SI p.51].
    public static let datePointerOnB1 = Fraction(30)  // chosen: not published (step 3b)

    // MARK: The pillars on b1, and the plates they carry

    /// A pillar standing on b1's rim. Its position is on b1 unturned; it turns with b1.
    public struct Pillar: Sendable, Equatable {
        public let name: String
        public let position: PlanePoint
        public let isLong: Bool
        /// From b1's front face to the top, and to the shoulder the plate sits on.
        public let height: Double
        public let shoulderHeight: Double
        /// Across the rim (tangential) and along it inwards (radial).
        public let width: Double
        public let depth: Double
        public let provenance: Provenance

        /// Above the shoulder the pillar goes on through its plate as a tenon half as wide and
        /// deep (chosen: not published, step 7c).
        public var tenonWidth: Double { width / 2 }
        public var tenonDepth: Double { depth / 2 }
        /// The plate on its shoulder: the Circular Plate on a long pillar, the Strap on a short one.
        public var plateThickness: Double { isLong ? circularPlateThickness : strapThickness }
        /// The middle of the hole through its end, from b1's front face: the pin rests on the
        /// plate's front, holding it down on the shoulder. The 2012 model gives "Shoulder to bottom
        /// of pin" as its plate's thickness, 1.5 mm for the short pillars and 2.0 for the long
        /// [FJ2012 §4.2.1, §4.2.2]; here it is this model's plate, whatever its thickness.
        public var pinHoleHeight: Double { shoulderHeight + plateThickness + pillarPinHole / 2 }  // [FJ2012 §4.2.1, §4.2.2]
        /// The pin, a millimeter proud of the tenon either side (chosen): no wider than the pillar.
        public var pinLength: Double { tenonWidth + 2.0 }  // chosen (step 36)
    }

    /// "All the pillars have shoulders and pierced ends for retaining pins" [F2021-SI §5.2]; the
    /// 2012 model, which the 2021 one cites for the pillars, has "a pierced end with a 1 mm
    /// diameter hole, intended for a fixing pin" [FJ2012 §2.7]. The hole runs across the rim
    /// (chosen: its direction isn't published), and the pin fills it: "Pin thickness: 1.0 mm"
    /// [FJ2012 §4.2.1, §4.2.2].
    public static let pillarPinHole = 1.0       // [FJ2012 §2.7]
    public static let pillarPinDiameter = 1.0   // [FJ2012 §4.2.1, §4.2.2]

    /// The long pillars [F2021-SI §6.2.2; FJ2012 §4.2.2]: 32.0 mm tall, 27.5 to the shoulder,
    /// 9.1 mm wide and 7.0 deep.
    static let longHeight = 32.0, longShoulder = 27.5, longWidth = 9.1, longDepth = 7.0   // [F2021-SI §6.2.2; FJ2012 §4.2.2]
    /// The short pillars [F2021-SI §6.2.2; FJ2012 §4.2.1]: 20.4 mm tall, 16.2 to the shoulder,
    /// 5.0 mm wide and 4.4 deep.
    static let shortHeight = 20.4, shortShoulder = 16.2, shortWidth = 5.0, shortDepth = 4.4  // [F2021-SI §6.2.2; FJ2012 §4.2.1]

    /// The four long pillars stand on b1's rim halfway between the spokes, 45° from each
    /// [FJ2012 §2.7.2; F2021-SI §5.2]. Their outer faces are flush with b1's root circle (chosen:
    /// where on the 7.8 mm rim [FJ2012 §2.6] isn't published).
    public static let longPillars: [Pillar] = (0..<4).map { k in
        let direction = GearSpec.b1.firstSpoke * 180 / .pi + 45 + 90 * Double(k)  // [FJ2012 §2.7.2]
        let radius = GearSpec.b1.rootRadius - longDepth / 2                         // chosen (step 3b)
        return Pillar(name: "long \(k + 1)", position: PlanePoint.origin.moved(radius, clockwiseFromTwelve: direction),
                      isLong: true, height: longHeight, shoulderHeight: longShoulder, width: longWidth, depth: longDepth,
                      provenance: .measured("45° from the spokes [FJ2012 §2.7.2]; radius chosen"))
    }

    /// The Strap, carried by the short pillars: inclined 11° to the spokes [F2021-SI p.37], to
    /// Spokes B and D, its B end turned anticlockwise towards Spoke A, as the 2021 layout draws it
    /// [F2021-SI Fig. S21]. Mercury's pin gear under its B end and Venus's under its D end stand
    /// over Spokes B and D, 5 to 7 mm off its center line (`FrontGearLayout`). Hypothetical: no Strap survives, only the short pillars'
    /// shoulders it sat on. Its
    /// width matches the D-plate soldered to it, 25.3 mm, "commensurate with the assumed width of
    /// the Strap, based on the separation of the short pillars" [F2021-SI p.36]; its length, 123.0
    /// mm, and thickness are the 2012 model's Date Plate on the same pillars [FJ2012 §4.2.1],
    /// 1.6 mm in 2021 [F2021-SI §6.2.2].
    public static let strapDirection = GearSpec.b1.firstSpoke * 180 / .pi + 90 - 11  // [F2021-SI p.37, Fig. S21] (step 7c)
    public static let strapWidth = 25.3       // [F2021-SI p.36]
    public static let strapLength = 123.0     // [FJ2012 §4.2.1]
    public static let strapThickness = 1.6    // [F2021-SI §6.2.2]

    /// The four short pillars: two pairs on opposite sides of b1, near Spokes B and D but not on
    /// them [FJ2012 §2.7.3; F2021-SI §5.2], standing under the Strap. The pair at Spoke B
    /// survives, and each stands where Fragment A's CT has its foot: 3.9° and 15.9° anticlockwise
    /// of Spoke B, 59.5 and 56.0 mm from b, 12.6 mm apart (step 51, docs/research.md, "The CT
    /// checks"; until step 52 they were chosen under the Strap's corners, 20.3 mm apart). The
    /// nearer one to b is moved out to 58.2 mm, so it stands on the rim drawn from 56.0
    /// [FJ2012 §2.6]: the CT reads the rim from 50.7, and FJ2012 is kept (step 51). None
    /// survives at Spoke D: that pair is the B pair turned half round (chosen). Both pairs stand
    /// inside the Strap's outline, not at its corners: the pillars on the CT are closer together
    /// than F2021-SI's 25.3 mm Strap, which it "assumed ... based on the separation of the short
    /// pillars" [F2021-SI p.36] (kept, recommended, owner OK'd, 2026-12-12).
    public static let shortPillars: [Pillar] = [0.0, 180.0].flatMap { turn in
        let spokeB = GearSpec.b1.firstSpoke * 180 / .pi + 90
        let feet: [(name: String, anticlockwiseOfB: Double, radius: Double)] = [
            ("1", 3.9, 59.5),                                             // measured on the CT [PAK2018] (step 51)
            ("2", 15.9, GearSpec.b1.rimInnerRadius! + shortDepth / 2),   // CT's angle; 56.0 out on the CT, moved onto the drawn rim (step 52)
        ]
        return feet.map { foot in
            Pillar(name: "short \(turn == 0 ? "B" : "D")\(foot.name)",
                   position: PlanePoint.origin.moved(foot.radius, clockwiseFromTwelve: spokeB + turn - foot.anticlockwiseOfB),
                   isLong: false, height: shortHeight, shoulderHeight: shortShoulder, width: shortWidth, depth: shortDepth,
                   provenance: turn == 0 ? .measured("on Fragment A's CT [PAK2018] (step 51)")
                                         : .chosen("the pair at Spoke B turned half round: none survives at Spoke D"))
        }
    }

    /// A point on b1 unturned, `along` the Strap's axis from the center (towards Spoke B when
    /// positive) and `across` it (clockwise of the axis when positive).
    public static func strapPoint(along: Double, across: Double) -> PlanePoint {
        PlanePoint.origin.moved(along, clockwiseFromTwelve: strapDirection)
            .moved(across, clockwiseFromTwelve: strapDirection + 90)
    }

    /// The Strap's four corners on b1 unturned.
    public static var strapCorners: [PlanePoint] {
        [(1.0, 1.0), (1.0, -1.0), (-1.0, -1.0), (-1.0, 1.0)].map {
            strapPoint(along: $0.0 * strapLength / 2, across: $0.1 * strapWidth / 2)
        }
    }

    /// The other way: how far `p`, on b1 unturned, lies along the Strap's axis and across it.
    public static func strapCoordinates(of p: PlanePoint) -> (along: Double, across: Double) {
        let direction = strapDirection * .pi / 180
        return (p.x * sin(direction) + p.y * cos(direction), p.x * cos(direction) - p.y * sin(direction))
    }

    /// The Circular Plate, on the long pillars: 130.0 mm across as the 2012 model's plate on the
    /// same pillars [FJ2012 §4.2.2], so it covers b1 out to its teeth; 2.0 mm thick [F2021-SI
    /// §6.2.2]. Its central hole is that plate's too, 40.0 mm across [FJ2012 §4.2.2] (until
    /// step 50 it was 18 mm, just round the output tubes, chosen). The fixed 56 in front of the
    /// plate and its sub-plate keep a bore round the tubes, whose outside is 8.8 mm from the axis
    /// [F2021-SI p.19], with 0.2 mm clearance (chosen).
    public static let circularPlateRadius = 65.0     // [FJ2012 §4.2.2]
    public static let circularPlateThickness = 2.0   // [F2021-SI §6.2.2]
    public static let circularPlateHole = 20.0       // [FJ2012 §4.2.2]: "Diameter of hole in centre 40.0 mm"
    public static let outputTubeClearance = 9.0      // chosen from [F2021-SI p.19]'s 8.8 mm tubes (step 3b)

    // MARK: The front plates

    /// The Dial Plate around the dial: 170.5 mm wide, IAM2016's preferred width (167 to 174), and
    /// 1.5 mm of plate below the dial's edge, measured on Fragment C, taken the same above
    /// [IAM2016 §1.5 (7–8)]. The Parapegma Plates above and below fill the rest of the face, which
    /// is taken as tall as the back plate, as IAM2016 §1.5 (8) assumes.
    public static let plateWidth = 170.5      // [IAM2016 §1.5 (8)]
    public static let dialMargin = 1.5        // [IAM2016 §1.5 (7)]: F3 measured, F1 taken equal

    public static let dialPlate: (minX: Double, maxX: Double, minY: Double, maxY: Double) = (
        -plateWidth / 2, plateWidth / 2, -(dialRadius + dialMargin), dialRadius + dialMargin)
    public static let upperParapegmaPlate: (minX: Double, maxX: Double, minY: Double, maxY: Double) = (
        -plateWidth / 2, plateWidth / 2, dialRadius + dialMargin, BackLayout.plate.maxY)
    public static let lowerParapegmaPlate: (minX: Double, maxX: Double, minY: Double, maxY: Double) = (
        -plateWidth / 2, plateWidth / 2, BackLayout.plate.minY, -(dialRadius + dialMargin))

    /// The front plates' thickness, taken as the back plate's (`BackLayout.plateThickness`).
    public static let plateThickness = BackLayout.plateThickness  // [P1974 p.20], pre-CT (step 4a)
    /// The gap between the long pillars' tops, the frontmost part on b1, and the front plates'
    /// back face. No paper gives it; the front plates stand 39.75 mm from the Main Plate's front,
    /// within Price's "ca. 40 mm" for the front assembly [P1974 p.20].
    public static let plateGap = 1.0  // chosen: bounded by [P1974 p.20] (step 4a)
    /// The front plates' middle plane, millimeters along +Z from b1's middle.
    public static let plateMiddle = GearSpec.b1.thickness / 2 + longHeight + plateGap + plateThickness / 2
    /// The front plates' front and back faces.
    public static var plateFront: Double { plateMiddle + plateThickness / 2 }
    public static var plateBack: Double { plateMiddle - plateThickness / 2 }
    /// The Dial Plate's round cutout, which the ring display fills: "approximately 132 mm" across
    /// [IAM2016 §3 (2)], taken as the zodiac's inner edge (66.54 mm radius), since the zodiac is
    /// engraved on the plate round it.
    public static let dialPlateHole = zodiacInner  // [IAM2016 §3 (2)]
}

extension PlanePoint {
    /// This point on b1 unturned, carried round by b1 turned `degrees` clockwise seen from the front.
    public func turned(_ degrees: Double) -> PlanePoint {
        let r = degrees * .pi / 180
        return PlanePoint(x: x * cos(r) + y * sin(r), y: -x * sin(r) + y * cos(r))
    }
}
