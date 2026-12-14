#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Where the Circular Plate and its gearing sit: the plate on the long pillars' shoulders; the one
/// layer of gears in front of it, the fixed 56 among them riveted to the sub-plate; the five
/// layers between the Strap and the plate; the true Sun's gears, pin and follower; and the output
/// tubes beyond Venus's; Mars's, Jupiter's and Saturn's trains with their pins and slots. Built in
/// steps 7d and 7e (docs/features/circular-plate.md). Positions are `PlanePoint`s on b1 unturned, which carries the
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

    /// The bar that holds the sub-plate to the Front Plate (step 8e). F2021-SI says only that the
    /// fixed 56 is "rivetted to a fixed Sub-Plate (not shown)" behind the Front Plate; with the
    /// Dial Plate's cutout open for the ring display, something has to reach from the sub-plate out
    /// to the plate's back face past the cutout. A flat bar, our interpretation, all chosen: it
    /// lies against the Front Plate's back face, thin enough to pass a gap over the long pillars'
    /// tops (the only parts below it that reach that far out, turning with b1), and runs straight
    /// down from the sub-plate to two rivets beyond b1's teeth and the cutout's edge.
    public static let subPlateBarDirection = 180.0  // chosen: straight down (step 8e)
    public static let subPlateBarWidth = 6.0        // chosen (step 8e)
    public static let subPlateBarSpan =
        (FrontGearLayout.b1Front + FrontLayout.longPillars[0].height + gap)...subPlateSpan.upperBound
    /// From the center out: from inside the sub-plate's edge, so the two overlap, to past its rivets.
    public static let subPlateBarReach = (subPlateRadius - 1.0)...(FrontLayout.dialPlateHole + 6.5)  // chosen (step 8e)
    /// The rivets' heads: low domes, on the back of what they hold.
    public static let rivetHeadDiameter = 1.6, rivetHeadHeight = 0.15  // chosen (step 8e)
    /// The bar's two rivets, side by side across it, 4 mm out past the cutout's edge.
    public static var subPlateBarRivets: [PlanePoint] {
        let out = PlanePoint.origin.moved(FrontLayout.dialPlateHole + 4.0, clockwiseFromTwelve: subPlateBarDirection)  // chosen (step 8e)
        return [-1.0, 1.0].map { side in out.moved(subPlateBarWidth / 4, clockwiseFromTwelve: subPlateBarDirection + 90 * side) }
    }
    /// The fixed 56's back face, where its rivets' heads are.
    public static var fixed56Back: Double { frontLayerMiddle - FrontGearing.fixed56.thickness / 2 }
    /// The fixed 56's three rivets, their heads on its back face, between its bore and its root
    /// (chosen, step 8e: the paper gives the riveting, not the rivets).
    public static var fixed56Rivets: [PlanePoint] {
        let r = (boreRadius + FrontGearing.fixed56.rootRadius) / 2
        return [0.0, 120, 240].map { PlanePoint.origin.moved(r, clockwiseFromTwelve: $0) }
    }

    /// The five layers between the Strap and the plate [F2021-SI §6.2.2], numbered from the back,
    /// each room for a 1.3 mm gear, with what the five leave of the 9.7 mm shared evenly between
    /// them. The first holds the true Sun's follower, the second the crank carrying its pin [F2021
    /// Fig. 6c]; the superior planets fill them all (`slotLayer`, `pinLayer`).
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
    /// spokes [F2021-SI p.51], and says the true Sun mechanism is "in line with Spoke D"
    /// [F2021-SI p.49]. Its distance, 41.2 mm, is measured on F2021 Fig. 6a (the 56's axis from
    /// the center over the plate's 65 mm radius).
    static let trueSunAxis = PlanePoint.origin.moved(41.2, clockwiseFromTwelve: FrontGearLayout.spokeDirection(3))  // chosen: as [F2021 Fig. 6a] draws it; Spoke D [F2021-SI p.49]

    /// The 52 meshes both 56s. Of the two places that do, the one clockwise of the true Sun's 56,
    /// seen from the front, as F2021 Fig. 6a draws it.
    static let axis52: PlanePoint = {
        let center = PlanePoint.origin
        let toFixed = FrontGearLayout.distance("fixed gear 56", "gear 52"), toSun = FrontGearLayout.distance("gear 52", "true Sun 56")
        let candidates = [true, false].map { BackLayout.meeting("gear 52", center, toFixed, trueSunAxis, toSun, left: $0) }
        let sunDirection = FrontGearAngles.direction(of: trueSunAxis)
        return candidates.first { p in
            let ahead = (FrontGearAngles.direction(of: p) - sunDirection + 360).truncatingRemainder(dividingBy: 360)
            return ahead > 0 && ahead < 180
        }!
    }()

    /// The 64 Mars and Jupiter share, measured on F2021 Fig. 6a about 30 mm out, 136° anticlockwise
    /// of the true Sun's 56 (137° clockwise from the figure's top, the 56 at 273°); set where it
    /// meshes the fixed 56, 30.25 mm out.
    static let axis64 = PlanePoint.origin.moved(FrontGearLayout.distance("fixed gear 56", "gear 64"),
                                                     clockwiseFromTwelve: FrontGearLayout.spokeDirection(3) - 136)  // chosen: as [F2021 Fig. 6a] draws it (step 7e)

    // MARK: The superior planets

    /// The spoke each slot gear stands on. The 2021 model lines the outputs up with b1's spokes
    /// for calibration [F2021-SI p.51] and has Mars, Jupiter and Saturn clockwise from the true Sun
    /// seen from the back [F2021-SI p.51; F2021 Fig. 6b]: anticlockwise from Spoke D seen from the
    /// front, so Spokes C, B and A, as [F2021 Fig. 3f]'s first column gives each mechanism's spoke.
    public static func spoke(_ planet: Planet.Name) -> Int {
        switch planet {
        case .mars: 2
        case .jupiter: 1
        case .saturn: 0
        case .mercury, .venus: preconditionFailure("CircularPlateLayout: \(planet) isn't on the Circular Plate")
        }  // [F2021-SI p.51; F2021 Fig. 6b]
    }

    /// The slot gear's axis: on its spoke, where it meshes the output gear at the center.
    static func slotAxis(_ planet: Planet.Name) -> PlanePoint {
        let t = FrontGearing.superiorTrain(planet)
        return PlanePoint.origin.moved(FrontGearLayout.distance(t.slotGear, t.output),
                                            clockwiseFromTwelve: FrontGearLayout.spokeDirection(spoke(planet)))
    }

    /// Which way the pin gear's axis stands from the slot gear's, degrees clockwise from 12 on b1
    /// unturned: straight out along its spoke, as [F2021-SI Fig. S23a] draws all three and its
    /// caption says ("outputs aligned on the spokes of b1"). From step 7e until step 39 Jupiter's
    /// was turned 235°: on the spoke, in that step's layers, its own 45 and 43 overlapped.
    public static func offsetDirection(_ planet: Planet.Name) -> Double {
        FrontGearLayout.spokeDirection(spoke(planet))  // [F2021-SI Fig. S23a, caption]
    }

    /// The pin gear's axis: the offset o from the slot gear's [F2021-SI Table S9].
    static func pinGearAxis(_ planet: Planet.Name) -> PlanePoint {
        slotAxis(planet).moved(Planet.Train.of(planet).baseDistance, clockwiseFromTwelve: offsetDirection(planet))
    }

    /// The idler, where it meshes both the third gear and the pin gear, on the side that clears
    /// the other trains and the output tubes (chosen, step 7e; the same sides fit step 39's layers).
    static func idlerAxis(_ planet: Planet.Name) -> PlanePoint {
        let t = FrontGearing.superiorTrain(planet)
        let left = planet != .jupiter  // chosen (step 7e)
        return BackLayout.meeting(t.idler, center(of: t.second)!, FrontGearLayout.distance(t.third, t.idler),
                                  pinGearAxis(planet), FrontGearLayout.distance(t.idler, t.pinGear), left: left)
    }

    /// The layer of a planet's slot and output gears, and of its third gear, idler and pin gear.
    /// The order is the 2021 model's as far as it is known (step 39). The output tubes nest in the
    /// order of the rings, so the output gears go back to front from the true Sun's follower: Mars,
    /// Jupiter, Saturn [F2021-SI §6.2.3]. Each slot gear is on the Strap's side of its pin gear
    /// [F2021 Fig. 6b], the pin gear at the plate on a wide hub, and Mars's 38 and Jupiter's 45
    /// are stacked on the 64's arbor at the plate [F2021 Supplementary Video S1, 0:42 to 1:40,
    /// which shows the order the parts go on, in perspective: not which layer each stands in].
    /// Of the four ways those three rules leave in five layers, only this one fits (chosen, step 39; a search
    /// over the pin gears' layers and the modules): Saturn's and Jupiter's small gears at the
    /// plate, Mars's one layer back beside Saturn's slot and output gears, so Mars's and
    /// Jupiter's pins each reach across a layer to their slot gears.
    public static func slotLayer(_ planet: Planet.Name) -> Int {
        switch planet {
        case .mars: 2
        case .jupiter: 3
        default: 4
        }  // order [F2021-SI §6.2.3]; layers chosen (step 39)
    }

    public static func pinLayer(_ planet: Planet.Name) -> Int {
        switch planet {
        case .mars: 4
        default: 5
        }  // chosen (step 39)
    }

    /// Each pin-and-slot pair turns on a stepped stud fixed to the plate: a hub for the pin gear,
    /// the one nearer the plate, and on the hub's end, the offset o away, a stud for the slot
    /// gear, as Video S1 shows them go on (Mars's pin gear a ring round its hub). The hub must
    /// hold the stud: o plus an arbor's radius plus 0.4 mm (chosen). The pin, d from the hub's
    /// axis, passes outside it: Mars's by 1.9 mm, Jupiter's by 5.1, Saturn's by 11.4.
    public static func studHubRadius(_ planet: Planet.Name) -> Double {
        Planet.Train.of(planet).baseDistance + FrontGearLayout.arborRadius + 0.4  // chosen (step 7e)
    }

    /// Whether the pin gear is the one nearer the plate, on the stud's hub.
    public static func pinGearIsOnHub(_ planet: Planet.Name) -> Bool { pinLayer(planet) > slotLayer(planet) }

    /// The slot in the slot gear, out from its axis: the pin runs between |d − o| and d + o
    /// (`FrontGearLayout.slot(forTravel:)`).
    public static func slot(_ planet: Planet.Name) -> ClosedRange<Double> {
        let t = Planet.Train.of(planet)
        return FrontGearLayout.slot(forTravel: abs(t.pinDistance - t.baseDistance)...(t.pinDistance + t.baseDistance))
    }
    public static let slotWidth = 2 * FrontGearLayout.pinRadius + 0.2  // chosen, as the followers' (step 7c)

    /// A Circular Plate gear's axis on b1 unturned.
    static func center(of gear: String) -> PlanePoint? {
        switch gear {
        case "fixed gear 56": return PlanePoint.origin
        case "gear 52": return axis52
        case "true Sun 56": return trueSunAxis
        case "gear 64": return axis64
        default: break
        }
        for planet in FrontGearing.superiorPlanets {
            let t = FrontGearing.superiorTrain(planet)
            switch gear {
            case t.third: return center(of: t.second)
            case t.idler: return idlerAxis(planet)
            case t.pinGear: return pinGearAxis(planet)
            case t.slotGear: return slotAxis(planet)
            case t.output: return PlanePoint.origin
            default: continue
            }
        }
        return nil
    }

    /// A Circular Plate gear's middle plane: the front layer, or its layer behind the plate.
    static func middle(ofGear gear: String) -> Double {
        for planet in FrontGearing.superiorPlanets {
            let t = FrontGearing.superiorTrain(planet)
            if [t.slotGear, t.output].contains(gear) { return layerMiddle(slotLayer(planet)) }
            if [t.third, t.idler, t.pinGear].contains(gear) { return layerMiddle(pinLayer(planet)) }
        }
        return frontLayerMiddle
    }

    static func layerBottom(_ n: Int) -> Double { layerMiddle(n) - layerThickness / 2 }

    /// The arbors through the plate and behind it: the 52's and the 64's, from the front layer back
    /// to the deepest gear they carry; the true Sun's 56's on to its crank [F2021-SI p.50]; each
    /// idler's stud from the plate to its layer; each pin-and-slot's stud, its hub from the plate to
    /// the nearer gear's back face and its offset stud on through the other gear to its pinned end (`studHubRadius`, `studEndHeight`).
    public static let arbors: [FrontGearLayout.Arbor] = {
        let saturn = FrontGearing.superiorTrain(.saturn)
        precondition(saturn.second == "gear 52", "CircularPlateLayout: Saturn's third gear rides on the 52")
        var arbors = [
            FrontGearLayout.Arbor(name: "gear 52", position: axis52, span: layerBottom(pinLayer(.saturn))...frontLayerTop),
            FrontGearLayout.Arbor(name: "gear 64", position: axis64,
                                  span: layerBottom(min(pinLayer(.mars), pinLayer(.jupiter)))...frontLayerTop),
            FrontGearLayout.Arbor(name: "true Sun 56", position: trueSunAxis,
                                  span: (layerMiddle(crankLayer) - crankThickness / 2)...frontLayerTop),
        ]
        for planet in FrontGearing.superiorPlanets {
            let t = FrontGearing.superiorTrain(planet)
            arbors.append(FrontGearLayout.Arbor(name: t.idler, position: idlerAxis(planet), span: layerBottom(pinLayer(planet))...plateBack))
            let near = max(pinLayer(planet), slotLayer(planet)), far = min(pinLayer(planet), slotLayer(planet))
            let (hubAxis, studAxis) = pinGearIsOnHub(planet) ? (pinGearAxis(planet), slotAxis(planet)) : (slotAxis(planet), pinGearAxis(planet))
            arbors.append(FrontGearLayout.Arbor(name: "\(planet.title) stud", position: studAxis,
                                                span: (layerBottom(far) - studEndHeight)...layerBottom(near)))
            arbors.append(FrontGearLayout.Arbor(name: "\(planet.title) hub", position: hubAxis, span: layerBottom(near)...plateBack))
        }
        return arbors
    }()

    /// Each stud's end stands past its far gear's face, with a pin across it that keeps the gear
    /// on: "a boss with a pin across it", as [F2021 Fig. 6b] and Video S1 draw them (recommended,
    /// owner OK'd, 2026-12-11, step 46). A render gives no sizes: the end is as wide as the stud
    /// and stands in the gap between two layers (`layerGap`, 0.53 mm), so it and its pin are
    /// smaller than the figure draws them, where they stand about a gear's thickness proud.
    public static let studEndHeight = 0.45   // chosen: within the gap between layers (step 46)
    public static let studPinRadius = 0.15   // chosen (step 46)
    public static let studPinLength = 2.6    // chosen: about twice the stud's width, as Fig. 6b draws it (step 46)
    /// The far gear of a planet's pin-and-slot pair, the one on the stud: the pin stands just past it.
    static func studLayer(_ planet: Planet.Name) -> Int { min(pinLayer(planet), slotLayer(planet)) }
    /// The pin's middle: halfway up the stud's end.
    public static func studPinMiddle(_ planet: Planet.Name) -> Double { layerBottom(studLayer(planet)) - studEndHeight / 2 }
    /// Where the stud stands, in b1's frame, and which way its pin lies: across the line from the
    /// plate's center (chosen), degrees clockwise from twelve.
    public static func studAxis(_ planet: Planet.Name) -> PlanePoint {
        pinGearIsOnHub(planet) ? slotAxis(planet) : pinGearAxis(planet)
    }
    public static func studPinDirection(_ planet: Planet.Name) -> Double {
        let axis = studAxis(planet)
        return atan2(axis.x, axis.y) * 180 / .pi + 90  // chosen (step 46)
    }

    /// The arbor's radius: the hubs' are `studHubRadius`, the others an ordinary arbor's.
    public static func radius(of arbor: FrontGearLayout.Arbor) -> Double {
        for planet in FrontGearing.superiorPlanets where arbor.name == "\(planet.title) hub" { return studHubRadius(planet) }
        return FrontGearLayout.arborRadius
    }

    /// The pin on a superior planet's pin gear stands on the gear's face towards the slot gear and
    /// reaches to the slot gear's far face, through the slot. The idler's teeth reach over the pin
    /// gear's rim, so the pin starts at the face, not inside the gear.
    public static func pinSpan(_ planet: Planet.Name) -> ClosedRange<Double> {
        let towards = slotLayer(planet) < pinLayer(planet) ? -1.0 : 1.0
        let face = layerMiddle(pinLayer(planet)) + towards * layerThickness / 2
        let through = layerMiddle(slotLayer(planet)) + towards * layerThickness / 2
        return min(face, through)...max(face, through)
    }

    // MARK: The true Sun's pin and follower

    /// The pin's distance from its gear's axis: Hipparchos' eccentricity, 1/24 of the gear's
    /// distance from the center [Almagest III.4], as `Sun` computes it: 1.72 mm.
    public static var trueSunPinDistance: Double { trueSunAxis.distance(to: PlanePoint.origin) * Sun.eccentricity.doubleValue }

    /// The crank on the 56's arbor behind the plate, carrying the pin [F2021-SI p.50; F2021 Fig.
    /// 6c]: 1 mm of metal beyond the pin (chosen).
    public static var crankRadius: Double { trueSunPinDistance + FrontGearLayout.pinRadius + 1.0 }  // chosen (step 7d)

    /// The follower pivots on the center and its slot holds the pin, as Mercury's and Venus's do
    /// (`FrontGearLayout.follower`): sizes chosen the same way.
    public static var follower: FrontGearLayout.Follower {
        let i = trueSunAxis.distance(to: PlanePoint.origin), d = trueSunPinDistance
        return FrontGearLayout.Follower(hubRadius: tubeRadius(.trueSun) + 1.0, length: i + d + 2.0, width: 3.0,
                                        slot: FrontGearLayout.slot(forTravel: (i - d)...(i + d)), slotWidth: slotWidth)
    }

    // MARK: The output tubes

    /// The Circular Plate's outputs, from the inside out in the customary order of the rings
    /// [F2021-SI §6.2.3]: the true Sun's, Mars's, Jupiter's, Saturn's, and outermost the Date's,
    /// fixed to the plate's front [F2021-SI p.51].
    public enum Tube: Int, Sendable, CaseIterable {
        case trueSun = 1, mars, jupiter, saturn, date
    }

    /// The tubes' outsides, spread evenly from Venus's tube to the Date tube's 8.8 mm, the radius of
    /// the whole output system [F2021-SI §3.4]: about 0.74 mm apart, as the four inside them, each 0.5 mm thick (chosen).
    public static func tubeRadius(_ tube: Tube) -> Double {
        let venus = FrontGearLayout.tubeRadius(.venus), outside = FrontGearLayout.tubeSystemRadius
        return venus + (outside - venus) * Double(tube.rawValue) / Double(Tube.date.rawValue)
    }
    public static let tubeWall = 0.5  // chosen (step 7d), as FJ2012's own model [FJ2012 §3.8]
    /// A tube's inside: what it is round passes through here.
    public static func tubeBore(_ tube: Tube) -> Double { tubeRadius(tube) - tubeWall }

    /// Where each tube starts: the true Sun's at its follower, each planet's at its output gear,
    /// the Date's at the plate's front face.
    public static func tubeStart(_ tube: Tube) -> Double {
        switch tube {
        case .trueSun: layerMiddle(followerLayer)
        case .mars: layerMiddle(slotLayer(.mars))
        case .jupiter: layerMiddle(slotLayer(.jupiter))
        case .saturn: layerMiddle(slotLayer(.saturn))
        case .date: plateFront
        }
    }

    /// A superior planet's output gear is fixed on its tube: its bore is the tube's outside.
    public static func outputBore(_ planet: Planet.Name) -> Double {
        switch planet {
        case .mars: tubeRadius(.mars)
        case .jupiter: tubeRadius(.jupiter)
        case .saturn: tubeRadius(.saturn)
        case .mercury, .venus: preconditionFailure("CircularPlateLayout: \(planet) has no output gear")
        }
    }

    /// The sub-plate's and the fixed 56's bore, round the Date tube. The plate's own hole is
    /// wider (`FrontLayout.circularPlateHole`).
    public static let boreRadius = FrontLayout.outputTubeClearance
}
