import Foundation

/// Where the Circular Plate and its gearing sit: the plate on the long pillars' shoulders; the one
/// layer of gears in front of it, the fixed 56 among them riveted to the sub-plate; the five
/// layers between the Strap and the plate; the true Sun's gears, pin and follower; and the output
/// tubes beyond Venus's. Built in step 7d (docs/features/circular-plate.md); Mars's, Jupiter's and
/// Saturn's trains join it in step 7e. Positions are `PlanePoint`s on b1 unturned, which carries the
/// plate round; depths are millimeters along +Z from b1's middle (CLAUDE.md, "Units").
///
/// The 2021 model has one layer of gearing in front of the plate and five between the Strap and
/// the plate, a single fixed 56 at the center driving everything, and its outputs lined up with
/// b1's spokes for calibration [F2021-SI §6.3, Fig. S23]. No paper gives the gears' places: they
/// are measured on F2021 Fig. 6a and fitted to the meshing distances, so `FrontGearLayout`'s
/// allowance holds as everywhere else.
public enum CircularPlateLayout {
    // MARK: Depths

    /// The plate's back face, on the long pillars' shoulders [F2021-SI §6.2.2], and its front face.
    public static let plateBack = FrontGearLayout.b1Front + FrontLayout.longPillars[0].shoulderHeight
    public static let plateFront = plateBack + FrontLayout.circularPlateThickness
    public static let plateMiddle = (plateBack + plateFront) / 2

    /// The gap a turning gear keeps from the plate it turns over (chosen, as the front dial's).
    static let gap = 0.3  // chosen: not published (step 7d)

    /// The layer in front of the plate: the fixed 56 and the gears the plate carries round it.
    public static let frontLayerMiddle = plateFront + gap + FrontGearing.fixed56.thickness / 2
    static let frontLayerTop = frontLayerMiddle + FrontGearing.fixed56.thickness / 2

    /// The fixed sub-plate the fixed 56 is riveted to, behind the Front Plate [F2021-SI p.50]: from
    /// the 56's front face to the Front Plate's back face. Its size isn't published; its radius is
    /// the 56's root, so the 52 the plate carries round it passes clear (chosen).
    public static let subPlateSpan = frontLayerTop...(FrontLayout.plateMiddle - FrontLayout.plateThickness / 2)
    public static let subPlateRadius = FrontGearing.fixed56.rootRadius  // chosen (step 7d)

    /// The five layers between the Strap and the plate [F2021-SI §6.2.2], numbered from the back,
    /// each room for a 1.3 mm gear, with what the five leave of the 9.7 mm shared evenly between them. Step 7d
    /// uses the first two: the true Sun's follower, then the crank carrying its pin [F2021 Fig. 6c].
    public static let strapFront = FrontGearLayout.strapBack + FrontLayout.strapThickness
    public static let layerCount = 5
    static let layerThickness = 1.3  // as GearSpec.hypothetical
    public static let layerGap = (plateBack - strapFront - Double(layerCount) * layerThickness) / Double(layerCount + 1)
    /// The middle of layer `n`, 1 to 5 from the back.
    public static func layerMiddle(_ n: Int) -> Double {
        precondition((1...layerCount).contains(n), "CircularPlateLayout: no layer \(n)")
        return strapFront + Double(n) * layerGap + (Double(n) - 0.5) * layerThickness
    }

    public static let followerLayer = 1, crankLayer = 2
    /// The follower's and the crank's own thickness, each at its layer's middle (chosen, as 7c's
    /// followers and disks).
    public static let followerThickness = 0.8, crankThickness = 1.0  // chosen (step 7d)

    // MARK: Axes

    /// The true Sun's 56, on the line of Spoke D: the 2021 model lines the outputs up with b1's
    /// spokes [F2021-SI p.51]. Its distance, 41.2 mm, is measured on F2021 Fig. 6a (the 56's axis
    /// from the center over the plate's 65 mm radius); which spoke is chosen, Fig. 6 showing none.
    static let trueSunAxis = PlanePoint(x: 0, y: 0).moved(41.2, clockwiseFromTwelve: FrontGearLayout.spokeDirection(3))  // measured on [F2021 Fig. 6a]; spoke chosen (step 7d)

    /// The 52 meshes both 56s. Of the two places that do, the one clockwise of the true Sun's 56,
    /// seen from the front, as F2021 Fig. 6a draws it.
    static let axis52: PlanePoint = {
        let center = PlanePoint(x: 0, y: 0)
        let toFixed = FrontGearLayout.distance("fixed 56", "52"), toSun = FrontGearLayout.distance("52", "true sun 56")
        let candidates = [true, false].map { BackLayout.meeting("52", center, toFixed, trueSunAxis, toSun, left: $0) }
        let sunDirection = FrontGearAngles.direction(of: trueSunAxis)
        return candidates.first { p in
            let ahead = (FrontGearAngles.direction(of: p) - sunDirection + 360).truncatingRemainder(dividingBy: 360)
            return ahead > 0 && ahead < 180
        }!
    }()

    /// A Circular Plate gear's axis on b1 unturned.
    static func center(of gear: String) -> PlanePoint? {
        switch gear {
        case "fixed 56": PlanePoint(x: 0, y: 0)
        case "52": axis52
        case "true sun 56": trueSunAxis
        default: nil
        }
    }

    /// The arbors through the plate: the 52's and the true Sun's 56's, from the front layer back
    /// through the plate; the true Sun's on to its crank [F2021-SI p.50]. The 52's carries
    /// Saturn's 61 behind the plate from step 7e.
    public static let arbors: [FrontGearLayout.Arbor] = [
        FrontGearLayout.Arbor(name: "52", position: axis52, span: plateBack...frontLayerTop),
        FrontGearLayout.Arbor(name: "true sun 56", position: trueSunAxis,
                              span: (layerMiddle(crankLayer) - crankThickness / 2)...frontLayerTop),
    ]

    // MARK: The true Sun's pin and follower

    /// The pin's distance from its gear's axis: Hipparchos' eccentricity, 1/24 of the gear's
    /// distance from the center [Almagest III.4], as `Sun` computes it: 1.72 mm.
    public static var trueSunPinDistance: Double { trueSunAxis.distance(to: PlanePoint(x: 0, y: 0)) * Sun.eccentricity.doubleValue }

    /// The crank on the 56's arbor behind the plate, carrying the pin [F2021-SI p.50; F2021 Fig.
    /// 6c]: 1 mm of metal beyond the pin (chosen).
    public static var crankRadius: Double { trueSunPinDistance + FrontGearLayout.pinRadius + 1.0 }  // chosen (step 7d)

    /// The follower pivots on the center and its slot holds the pin, as Mercury's and Venus's do
    /// (`FrontGearLayout.follower`): sizes chosen the same way.
    public static var follower: FrontGearLayout.Follower {
        let i = trueSunAxis.distance(to: PlanePoint(x: 0, y: 0)), d = trueSunPinDistance
        return FrontGearLayout.Follower(hubRadius: tubeRadius(.trueSun) + 1.0, length: i + d + 2.0, width: 3.0,
                                        slot: (i - d - 1.0)...(i + d + 1.0), slotWidth: 2 * FrontGearLayout.pinRadius + 0.2)  // chosen (step 7d)
    }

    // MARK: The output tubes

    /// The Circular Plate's outputs, from the inside out in the customary order of the rings
    /// [F2021-SI §6.2.3]: the true Sun's, Mars's, Jupiter's, Saturn's, and outermost the Date's,
    /// fixed to the plate's front [F2021-SI p.51]. Mars's, Jupiter's and Saturn's are drawn from
    /// step 7e.
    public enum Tube: Int, Sendable, CaseIterable {
        case trueSun = 1, mars, jupiter, saturn, date
    }

    /// The tubes' outsides, spread evenly from Venus's tube to the Date tube's 8.8 mm, the radius of
    /// the whole output system [F2021-SI p.19]: 0.98 mm apart, each 0.5 mm thick (chosen).
    public static func tubeRadius(_ tube: Tube) -> Double {
        let venus = FrontGearLayout.tubeRadius(.venus), outside = 8.8  // [F2021-SI p.19]
        return venus + (outside - venus) * Double(tube.rawValue) / Double(Tube.date.rawValue)
    }
    public static let tubeWall = 0.5  // chosen (step 7d), as FrontGearLayout's tubes

    /// Where each tube starts: the true Sun's at its follower, the Date's at the plate's front face.
    public static func tubeStart(_ tube: Tube) -> Double {
        switch tube {
        case .trueSun: layerMiddle(followerLayer)
        case .date: plateFront
        case .mars, .jupiter, .saturn: preconditionFailure("CircularPlateLayout: \(tube)'s tube comes in step 7e")
        }
    }

    /// The plate's central hole, the sub-plate's and the fixed 56's bore: round the Date tube.
    public static let boreRadius = FrontLayout.circularPlateHole
}
