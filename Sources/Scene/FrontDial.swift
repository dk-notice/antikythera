import Geometry
import Mechanism

/// The front dial in 3D, placed for a moment, in three groups: with the front plate, the Dial
/// Plate round the dial with the zodiac engraved on it and the sink's drilled floor, and the
/// calendar ring turned in its sink with its peg in a hole (`plateItems`); with the ring display
/// (`Plate.display`), the 2021 display's rings and everything resting on them: the planets'
/// stones and synodic marks, the eclipse-limit triangles and the Age of the Moon scale, the Date
/// pointer and the Sun's pointer on their posts, the golden sphere in its rays (`displayItems`); with its own
/// plates entry, the Earth's dome on the Moon phase cylinder, which covers the phase gearing
/// (`domeItems`, step 26c); and always, the parts on the central arbor and tubes: the Moon phase
/// cylinder with its pointer and phase sphere, the lunar-day pointer, the Dragon Hand, b0 and q1
/// (`items`). Where
/// each turns to comes from Mechanism (`FrontDials`); this only draws them.
///
/// Depths, back to front, all chosen (step 6b) but the sink's: the Dial Plate, its front face
/// flush with the calendar ring's. The display's rings are open, their faces flush, a little in
/// front of the plate (`ringsProud`), each held from behind by arms on a hub on the end of its own
/// output tube (step 28, from F2021's "nested tubes with arms supporting the rings" and Fig. 6f).
/// A ring's arms pass behind the rings inside it, so they lie at staggered depths: Mercury's, the
/// innermost, in its own layer, the Date ring's deepest. The outer tubes are the shorter ones, so
/// each ends behind the arms of the rings inside it. Each planet's stone sits on its ring's face,
/// so the pointers start a stone's height above the rings (`stackBase`).
/// Above that, a gap apart: the Date pointer on a post at its inner end, on the Date ring; the
/// Sun's pointer on a post under the golden sphere, on the Sun's ring ("the true Sun ring has a
/// little golden sphere with pointer" [F2021 Fig. 7]); then the parts that turn on the central
/// axis and so pass over the Sun's post: with the 354 ring the lunar-day pointer, with the Dragon
/// Hand the hand, then the Moon phase cylinder of Fragment C (step 40), its disc to the front and
/// its rim standing back: the Moon pointer on its rim, q1 in its disc, turned by b0 inside it,
/// and the phase sphere in its edge hole, centered on q1's arbor along the pointer's radius
/// (step 16a). The Moon's parts stand so the lowest of them, the rim, is a gap above the golden
/// sphere; with either optional pointer they are lifted until it clears that pointer by a gap
/// (`lifts`), so the stack without them is unchanged by either.
@MainActor
public struct FrontDial {
    static let plateFront = FrontLayout.plateMiddle + FrontLayout.plateThickness / 2
    static let plateBack = FrontLayout.plateMiddle - FrontLayout.plateThickness / 2
    static let gap = 0.3  // chosen: not published (step 6b), as on the back

    /// The engraving's middle, so it stands 0.05 mm proud of the front face, as on the back.
    static let engravingMiddle = plateFront + BackDialPointers.engravingDepth / 2 - 0.01  // chosen (step 6b)

    /// The display's rings, outermost first, in `FrontLayout.rings`' order from the outside in.
    static let displayOrder = ["date", "saturn", "jupiter", "mars", "sun", "venus", "mercury"]
    /// Open rings with their faces flush, each held from behind by arms on its own tube [F2021,
    /// abstract: "nested tubes with arms supporting the rings"; F2021-SI §6.4.1 "annular rings";
    /// F2021 Fig. 6f] (step 28; until then each was a whole disc, stacked 0.3 mm apart). The faces
    /// stand `ringsProud` in front of the Dial Plate so the deepest arms, the Date ring's, clear
    /// the sub-plate behind the plate (`CircularPlateLayout.subPlateSpan`) by `armGap`.
    static let ringThickness = 0.3  // chosen (step 6b)
    static let armThickness = 0.2, armGap = 0.1  // chosen (step 28)
    /// Four arms to a ring, as [F2021 Fig. 5c, d] draw Venus's and Mercury's (step 42; three
    /// from step 28, chosen).
    static let armWidth = 1.5  // chosen (step 28)
    static let armCount = 4    // chosen: as [F2021 Fig. 5c, d] draw them (step 42)
    /// How far the hub round each ring's tube reaches beyond the tube (chosen, step 28).
    static let hubRim = 0.8
    static var ringsProud: Double {
        ringThickness + Double(displayOrder.count - 1) * (armGap + armThickness) + armGap - FrontLayout.plateThickness
    }
    static var ringFront: Double { plateFront + ringsProud }
    /// The middle of the display ring `name`: all at one depth.
    static func ringMiddle(_ name: String) -> Double {
        precondition(displayOrder.contains(name), "FrontDial: no display ring \(name)")
        return ringFront - ringThickness / 2
    }
    /// How far behind its ring's middle a ring's arms lie. A ring's arms pass behind the rings
    /// inside it, so the innermost, Mercury's, lie in its own layer and each further ring's a
    /// layer deeper: the Date ring's deepest.
    static func armDrop(_ name: String) -> Double {
        let inside = displayOrder.count - 1 - displayOrder.firstIndex(of: name)!
        guard inside > 0 else { return 0 }
        return ringThickness / 2 + Double(inside) * (armGap + armThickness) - armThickness / 2
    }
    /// The middle of a ring's arms and hub, where its tube ends.
    static func armMiddle(_ name: String) -> Double { ringMiddle(name) - armDrop(name) }
    /// The arms' and hub's thickness: the ring's own for Mercury's, in its layer.
    static func armLayerThickness(_ name: String) -> Double { armDrop(name) == 0 ? ringThickness : armThickness }
    /// The output tube each display ring is held by (step 8e).
    static func tubeRadius(ofRing name: String) -> Double {
        switch name {
        case "date": CircularPlateLayout.tubeRadius(.date)
        case "saturn": CircularPlateLayout.tubeRadius(.saturn)
        case "jupiter": CircularPlateLayout.tubeRadius(.jupiter)
        case "mars": CircularPlateLayout.tubeRadius(.mars)
        case "sun": CircularPlateLayout.tubeRadius(.trueSun)
        case "venus": FrontGearLayout.tubeRadius(.venus)
        case "mercury": FrontGearLayout.tubeRadius(.mercury)
        default: preconditionFailure("FrontDial: no display ring \(name)")
        }
    }
    /// The outside of whatever passes through a ring's hub: the next ring's tube, or for
    /// Mercury's, the nodes' tube (the widest of the mean Sun's, the nodes' and the central arbor).
    static func passingThrough(ring name: String) -> Double {
        let next = displayOrder.firstIndex(of: name)! + 1
        return next < displayOrder.count ? tubeRadius(ofRing: displayOrder[next]) : FrontGearLayout.tubeRadius(.nodes)
    }
    /// A ring's hub: its hole clear of what passes through it, inside its own tube's bore, so the
    /// hub sits on the tube's end; out `hubRim` beyond the tube.
    static func hub(_ name: String) -> ClosedRange<Double> {
        (passingThrough(ring: name) + FrontDialLayout.displayClearance)...(tubeRadius(ofRing: name) + hubRim)
    }
    /// A ring's edges: a narrow gap, twice `displayClearance`, between each and the next.
    static func ringEdges(_ name: String) -> ClosedRange<Double> {
        let ring = FrontLayout.ring(name), c = FrontDialLayout.displayClearance
        // Mercury's ring reaches in to the Moon phase cylinder, which at Fragment C's 60 mm ends
        // short of the 34.5 mm measured on [F2021 Fig. 7]'s drum; its stone and marks stay on
        // the figure's band (owner, 2026-12-11, step 40).
        let inner = name == "mercury" ? FrontDialLayout.moonCylinderRadius : ring.innerRadius
        return (inner + c)...(ring.outerRadius - c)
    }
    /// Where the Date pointer's riser stands: on the middle of the open Date ring, under the pointer
    /// (chosen, step 28; it stood 0.5 mm out from the pointer's inner end on the whole disc).
    static var dateRiserOut: Double { (ringEdges("date").lowerBound + ringEdges("date").upperBound) / 2 }
    /// A display ring's mesh, centered on its ring's middle: the ring, its hub and its arms.
    static func heldRing(_ name: String) -> Mesh {
        let edges = ringEdges(name)
        return RingShape.held(inner: edges.lowerBound, outer: edges.upperBound, thickness: ringThickness, hub: hub(name),
                              arms: armCount, armWidth: armWidth, armThickness: armLayerThickness(name), armDrop: armDrop(name))
    }
    /// The central arbor, one shaft from b3 behind the Main Plate out through every tube to the
    /// Moon phase cylinder (step 32; until then a thinner shaft behind b1 and another in front).
    static var arborBack: Double { BackLayout.shaft(of: BackLayout.axis("b")).lowerBound }
    /// b0's hole, on the end of the mean Sun's tube: the central arbor passes up through it, so
    /// just clear of the arbor, inside the tube's bore (step 19b).
    static let b0Bore = BackLayout.centralArborRadius + FrontDialLayout.displayClearance

    static var displayFront: Double { ringFront }
    /// The top of the stones, all on rings at one depth: the pointers start above it.
    static var stackBase: Double { displayFront + FrontDialLayout.stoneHeight }
    static var dateMiddle: Double { stackBase + gap + FrontDialLayout.datePointer.thickness / 2 }
    static var sunMiddle: Double {
        dateMiddle + FrontDialLayout.datePointer.thickness / 2 + gap + FrontDialLayout.sunPointer.thickness / 2
    }
    /// The Sun's rays, in the pointer's layer and as thick, a hair (0.02 mm, as between the back
    /// gears' faces) nearer the front, so the star's faces and the pointer's aren't in one plane,
    /// where they would flicker (chosen, step 42).
    static var sunRaysMiddle: Double { sunMiddle + 0.02 }
    static var sunSphereMiddle: Double { sunMiddle + FrontDialLayout.sunPointer.thickness / 2 + FrontDialLayout.sunSphereDiameter / 2 }
    /// How far the Moon's parts reach below the cylinder's inside face, where the phase sphere's
    /// arbor lies when it is behind the disc; with the rod on the front the arbor, q1 and b0 stand
    /// higher (`phaseAxleMiddle`), so the same reach covers them. The cylinder's rim is the lowest
    /// (step 40; until then b0, under q1), "such that,
    /// with a reasonable working clearance between the two indicators, a spur wheel ... lies in
    /// the right plane to engage the contrate wheel" [W2006 p.328].
    static var moonReach: Double {
        max(FrontDialLayout.moonCylinderRimHeight, FrontDialLayout.b0BelowAxle + FrontGearing.gear("b0").spec.thickness / 2,
            MoonPhaseAnomaly.pinGearBelowAxle + MoonPhaseAnomaly.thickness / 2,
            FrontGearing.q1.tipRadius, FrontDialLayout.moonSphereDiameter / 2)
    }
    /// The cylinder's inside face and its disc's front face. The Moon's parts stand so the
    /// lowest is a gap above the golden sphere.
    static var cylinderBack: Double { sunSphereTop + gap + moonReach }
    /// The phase sphere's arbor, q1's center and the sphere's: in the plane of the cylinder's
    /// inside face, or above the disc when it is the rod on the front
    /// (`FrontDialLayout.phaseAxleRise`).
    static func phaseAxleMiddle(_ cylinder: ReconstructionOptions.MoonCylinder) -> Double {
        cylinderBack + FrontDialLayout.phaseAxleRise(cylinder)
    }
    static var cylinderFront: Double { cylinderBack + FrontDialLayout.moonCylinderDiscThickness }
    /// The Moon pointer, on the cylinder's rim, its front face a hair behind the disc's: it
    /// starts inside the rim's wall, and two faces in one plane flicker.
    static var moonMiddle: Double { cylinderFront - 0.02 - FrontDialLayout.moonPointer.thickness / 2 }  // chosen (step 40)
    /// The central arbor's squared end stands this far proud of the disc, under the dome (chosen,
    /// step 40): the dome's post stands on it.
    static let arborProud = 0.5
    /// The top of the golden sphere: the central parts above it pass over the Sun's post.
    static var sunSphereTop: Double { sunSphereMiddle + FrontDialLayout.sunSphereDiameter / 2 }
    /// The lunar-day pointer just over the golden sphere (step 8e: it was under the Sun's pointer).
    static var lunarDayMiddle: Double {
        sunSphereTop + gap + FrontDialLayout.lunarDayPointer.thickness / 2
    }
    /// How far the Moon's parts are lifted when the lunar-day pointer is drawn.
    static let lunarLift = FrontDialLayout.lunarDayPointer.thickness + gap
    /// The Dragon Hand just over the golden sphere, or above the lunar-day pointer when that is drawn.
    static var dragonMiddle: Double {
        sunSphereTop + gap + FrontDialLayout.dragonHand.thickness / 2
    }

    // Carman & Di Cocco's phase gears (`MoonPhaseAnomaly`), as depths below the sphere's arbor
    // (negative: towards the dial), the same in both arrangements but the stud's top.
    /// Where the stud steps from the slot gear's axis to the pin gear's: a hair (0.02 mm, as
    /// between the back gears' faces) below the slot gear's lower face, so the step's shoulder,
    /// which reaches out past the gear's hole, isn't in one plane with that face, where the two
    /// would flicker.
    static var anomalyStudStep: Double { -(MoonPhaseAnomaly.slotGearBelowAxle + MoonPhaseAnomaly.thickness / 2 + 0.02) }
    /// The stud's lower end: the pin gear's lower face.
    static var anomalyStudBottom: Double { -(MoonPhaseAnomaly.pinGearBelowAxle + MoonPhaseAnomaly.thickness / 2) }
    /// The stud's top: the disc's inside face with the rod on the front, where the arbor stands
    /// `phaseAxleRise` above it; the bridge's lower face, on the cheeks, with the arbor behind.
    static func anomalyStudTop(_ cylinder: ReconstructionOptions.MoonCylinder) -> Double {
        cylinder == .rodOnFront ? -FrontDialLayout.phaseAxleRise(cylinder) : -anomalyBridgeBelowAxle - MoonPhaseAnomaly.bridgeThickness / 2
    }
    /// The bridge's middle below the arbor: lying on the cheeks.
    static var anomalyBridgeBelowAxle: Double {
        FrontDialLayout.moonCheekHeight + FrontDialLayout.phaseArborSunk + MoonPhaseAnomaly.bridgeThickness / 2
    }
    /// The pin, from the pin gear's middle up through the slot to a little past the slot gear.
    static var anomalyPinSpan: ClosedRange<Double> {
        -MoonPhaseAnomaly.pinGearBelowAxle...(-(MoonPhaseAnomaly.slotGearBelowAxle - MoonPhaseAnomaly.thickness / 2 - 0.1))
    }

    /// b0 on the mean Sun's tube, meshing q1 below its axle (`FrontDialLayout.b0BelowAxle`).
    static func b0Middle(_ cylinder: ReconstructionOptions.MoonCylinder) -> Double {
        phaseAxleMiddle(cylinder) - FrontDialLayout.b0BelowAxle
    }

    /// How far the optional pointers lift what lies above them: the Dragon Hand by the lunar-day
    /// pointer's room; the Moon's parts (cylinder, pointer, phase sphere and its arbor, b0, q1) until the
    /// lowest of them (`moonReach`) is a gap clear of the highest optional pointer.
    static func lifts(lunarDay: Bool, dragonHand: Bool) -> (dragonHand: Double, moon: Double) {
        let lunar = lunarDay ? lunarLift : 0
        var hubsTop: Double?
        if lunarDay { hubsTop = lunarDayMiddle + FrontDialLayout.lunarDayPointer.thickness / 2 }
        if dragonHand { hubsTop = dragonMiddle + lunar + FrontDialLayout.dragonHand.thickness / 2 }
        guard let top = hubsTop else { return (lunar, 0) }
        return (lunar, max(0, top + gap - (cylinderBack - moonReach)))
    }
    /// The eclipse-limit triangles, engraved on the true Sun's ring's face, standing 0.05 mm proud
    /// as the plates' engraving does.
    static var limitsMiddle: Double { engravingMiddle(onRing: "sun") }
    /// The middle of an engraving on the face of the display ring `name`, standing 0.05 mm proud
    /// as the plates' engraving does (chosen, step 7b).
    static func engravingMiddle(onRing name: String) -> Double {
        ringMiddle(name) + ringThickness / 2 + BackDialPointers.engravingDepth / 2 - 0.01  // chosen (step 7b)
    }

    private struct Part {
        let mesh: MeshHandle
        let z: Double
        let material: Material
        /// Its name in `Connections`, which gives its evidence class.
        let name: String
    }

    /// Fixed on the plate: the plate round the dial, the zodiac band, the sink's floor.
    private let plate: [Part]
    /// The zodiac's engraving, fixed on the plate, in each language of its signs (step 27h).
    private let zodiac: [LetteringLanguage: [Part]]
    /// For each kind of ring, the sink's drilled floor, fixed on the plate: the pieces round the
    /// holes that survive, then the rest (step 27f).
    private let sinkFloor: [ReconstructionOptions.CalendarRingKind: [Part]]
    /// Turning with the calendar ring: the ring and, for each kind, its engraving; its peg (placed
    /// at `pegOnRing`).
    private let ring: Part
    private let ringEngraving: [ReconstructionOptions.CalendarRingKind: [LetteringLanguage: [Part]]]
    private let peg: Part
    /// The display's rings, the Date's and the Sun's, each turning with its pointer; the planets',
    /// each turning with its stone; the eclipse-limit triangles on the Sun's ring.
    private let dateRing: Part, sunRing: Part
    private let planetRings: [Planet.Name: Part]
    private let eclipseLimits: Part
    /// The Age of the Moon scale on the Sun's ring (step 26c), in each language of its numerals.
    private let ageOfTheMoon: [LetteringLanguage: Part]
    /// Each planet ring's synodic marks and index letters, each in its mark's frame, turned to
    /// where the mark stands on its ring (`SynodicScale.degrees`, which the calibration sets).
    private let synodicMarks: [(mark: SynodicScale.Mark, part: Part)]
    /// Each planet's stone on its ring and, for the superior planets, the small opposition stone.
    private let stones: [Planet.Name: Part]
    private let oppositionStone: MeshHandle
    private let dragonHand: Part
    /// The pointers, the Date's and the Sun's each with a post joining it to its ring, the
    /// golden sphere, the Moon pointer, the phase sphere's two halves, and the central arbor with
    /// its squared end in the Moon phase cylinder.
    private let datePointer: Part, dateRiser: Part, sunPointer: Part, sunPost: Part
    private let sunSphere: Part
    /// The Sun's rays, a flat star in the pointer's layer under the sphere (step 42).
    private let sunRays: Part
    private let moonPointer: Part, arbor: Part, arborEnd: Part
    /// The lunar-day pointer, with the 354 ring only, its hub riding on the nodes' tube with the
    /// Dragon Hand fitted, else on the mean Sun's (`FrontDialLayout.lunarDayHub`). Its train isn't
    /// drawn (owner, 2026-12-07).
    private let lunarDayPointer: [Bool: Part]
    /// The mean Sun's tube, from its bar to b0 (or Carman & Di Cocco's input gear), and the nodes' from its 48 to the Dragon Hand: one
    /// millimeter long, stretched to reach (they rise with the lifts).
    private let unitTube: [FrontGearLayout.Tube: MeshHandle]
    /// b0 on the mean Sun's tube, with the 2021 phase gearing only; q1 in the Moon phase cylinder
    /// and the phase sphere's arbor along the pointer's radius, always (q1 turned round under
    /// Carman & Di Cocco's gearing).
    private let b0: Part, q1: MeshHandle, phaseAxle: [ReconstructionOptions.MoonCylinder: MeshHandle]
    /// Carman & Di Cocco's phase gears (`MoonPhaseAnomaly`, step 43), drawn with their setting
    /// in place of b0: the input gear on the mean Sun's tube, the pin gear with its pin, the slot
    /// gear over it, the stud's two lengths (the upper from its holder through the slot gear, by
    /// arrangement; the lower through the pin gear) and the bridge on the cheeks.
    private let anomalyGears: [String: MeshHandle], anomalyPin: MeshHandle, anomalyStudLower: MeshHandle
    private let anomalyStudUpper: [ReconstructionOptions.MoonCylinder: MeshHandle], anomalyBridge: MeshHandle
    /// b0's faces and q1's back, and Carman & Di Cocco's three gears', for their labels (step 20b).
    let gearFaces: [GearLabels.Face]
    private let halfSphere: MeshHandle
    /// The Earth's dome on its collar, standing on the Moon phase cylinder (step 26c; step 40),
    /// the cylinder (step 40; from step 28 a flat disc) and the lost spacer on its back.
    /// The cylinder and the sphere's arbor are drawn in both arrangements
    /// (`ReconstructionOptions.MoonCylinder`, step 41).
    private let earthDome: MeshHandle, moonCylinder: [ReconstructionOptions.MoonCylinder: MeshHandle], moonSpacer: MeshHandle
    nonisolated static let cylinders: [ReconstructionOptions.MoonCylinder] = [.rodOnFront, .arborBehind]

    init(meshes: MeshList) throws {
        let t = FrontLayout.plateThickness, sink = FrontDialLayout.ringThickness
        let rect = FrontLayout.dialPlate
        let engraving = BackDialLayout.engravingWidth, depth = BackDialPointers.engravingDepth
        plate = [
            Part(mesh: try meshes.add(PlateShape.mesh(minX: rect.minX, maxX: rect.maxX, minY: rect.minY, maxY: rect.maxY,
                                                           thickness: t, holeRadius: FrontLayout.dialRadius)),
                 z: FrontLayout.plateMiddle, material: .bronze, name: "Dial Plate"),
            Part(mesh: try meshes.add(RingShape.mesh(inner: FrontLayout.dialPlateHole, outer: FrontLayout.calendarInner, thickness: t)),
                 z: FrontLayout.plateMiddle, material: .bronze, name: "Dial Plate"),
        ]
        // The zodiac's engraving in two parts, what Fragment C keeps and the rest, so the
        // evidence view tells them apart; together they are the whole (step 27f).
        var zodiacs: [LetteringLanguage: [Part]] = [:]
        for language in LetteringLanguage.allCases {
            zodiacs[language] = [
                Part(mesh: try meshes.add(FrontScalesShape.zodiac(width: engraving, depth: depth, drawing: .surviving, language: language)),
                     z: Self.engravingMiddle, material: .engraving, name: "Zodiac Scale"),
                Part(mesh: try meshes.add(FrontScalesShape.zodiac(width: engraving, depth: depth, drawing: .lost, language: language)),
                     z: Self.engravingMiddle, material: .engraving, name: "Zodiac Scale, reconstructed"),
            ]
        }
        zodiac = zodiacs
        var floors: [ReconstructionOptions.CalendarRingKind: [Part]] = [:]
        var engravings: [ReconstructionOptions.CalendarRingKind: [LetteringLanguage: [Part]]] = [:]
        for kind in [ReconstructionOptions.CalendarRingKind.egyptian365, .lunar354] {
            let degrees = FrontDialLayout.holeDegrees(kind)
            let kept = MarkingEvidence.survivingHoles(kind)
            func floor(_ holes: Set<Int>, _ name: String) throws -> Part {
                Part(mesh: try meshes.add(RingShape.drilled(inner: FrontLayout.calendarInner, outer: FrontLayout.dialRadius,
                                                                 thickness: t - sink, holeCircle: FrontLayout.holeCircleRadius,
                                                                 holeDegrees: degrees, holeDiameter: FrontDialLayout.holeDiameter,
                                                                 only: holes)),
                     z: Self.plateBack + (t - sink) / 2, material: .bronze, name: name)
            }
            floors[kind] = [try floor(kept, "Dial Plate"),
                            try floor(Set(degrees.indices).subtracting(kept), "Dial Plate holes, reconstructed")]
            func scale(_ letters: LetteringShape.Letters, _ language: LetteringLanguage, _ name: String) throws -> Part {
                Part(mesh: try meshes.add(FrontScalesShape.calendar(kind, width: engraving, depth: depth, drawing: letters,
                                                                         language: language)),
                     z: Self.engravingMiddle, material: .engraving, name: name)
            }
            for language in LetteringLanguage.allCases {
                engravings[kind, default: [:]][language] = [try scale(.surviving, language, "Egyptian Calendar Scale"),
                                                            try scale(.lost, language, "Egyptian Calendar Scale, reconstructed")]
            }
        }
        sinkFloor = floors
        ringEngraving = engravings
        let c = FrontDialLayout.ringClearance
        ring = Part(mesh: try meshes.add(RingShape.mesh(inner: FrontLayout.calendarInner + c, outer: FrontLayout.dialRadius - c,
                                                             thickness: sink)),
                    z: Self.plateFront - sink / 2, material: .bronze, name: "Egyptian calendar ring")
        peg = Part(mesh: try meshes.add(ShaftShape.mesh(radius: FrontDialLayout.pegDiameter / 2, length: t - sink)),
                   z: Self.plateBack + (t - sink) / 2, material: .bronze, name: "Egyptian calendar ring pin")

        dateRing = Part(mesh: try meshes.add(Self.heldRing("date")), z: Self.ringMiddle("date"), material: .bronze, name: "Date ring")
        datePointer = Part(mesh: try meshes.add(PointerShape.frontMesh(FrontDialLayout.datePointer)), z: Self.dateMiddle,
                           material: .darkBronze, name: "Date pointer")
        // The Date pointer stands above the rings and stones, to clear the planets':
        // a post under its inner end holds it on the Date ring.
        let riserFrom = Self.ringFront
        let riserTo = Self.dateMiddle - FrontDialLayout.datePointer.thickness / 2
        dateRiser = Part(mesh: try meshes.add(ShaftShape.mesh(radius: FrontDialLayout.datePointer.width / 2, length: riserTo - riserFrom)),
                         z: (riserFrom + riserTo) / 2, material: .darkBronze, name: "Date pointer")
        sunRing = Part(mesh: try meshes.add(Self.heldRing("sun")), z: Self.ringMiddle("sun"), material: .paleBronze,
                       name: "true Sun ring")
        // The Sun's pointer stands over the Date pointer: a post under the golden sphere holds it
        // on the Sun's ring (step 8e, chosen). Gray, as the pointer: hypothetical.
        let postFrom = Self.ringFront
        let postTo = Self.sunMiddle - FrontDialLayout.sunPointer.thickness / 2
        sunPost = Part(mesh: try meshes.add(ShaftShape.mesh(radius: FrontDialLayout.sunPointer.width / 2, length: postTo - postFrom)),
                       z: (postFrom + postTo) / 2, material: .darkPaleBronze, name: "true Sun pointer")
        planetRings = try Dictionary(uniqueKeysWithValues: Planet.Name.allCases.map { planet in
            (planet, Part(mesh: try meshes.add(Self.heldRing(planet.rawValue)), z: Self.ringMiddle(planet.rawValue),
                          material: .paleBronze, name: Connections.planetPart(planet, "ring")))
        })
        eclipseLimits = Part(mesh: try meshes.add(FrontScalesShape.eclipseLimits(depth: BackDialPointers.engravingDepth)),
                             z: Self.limitsMiddle, material: .engraving, name: "eclipse limits")
        ageOfTheMoon = try Dictionary(uniqueKeysWithValues: LetteringLanguage.allCases.map { language in
            (language, Part(mesh: try meshes.add(FrontScalesShape.ageOfTheMoon(width: engraving, depth: depth, language: language)),
                            z: Self.limitsMiddle, material: .engraving, name: "Age of the Moon scale"))
        })
        synodicMarks = try SynodicScale.marks.map { mark in
            (mark, Part(mesh: try meshes.add(FrontScalesShape.synodicMark(mark, width: engraving, depth: depth)),
                        z: Self.engravingMiddle(onRing: mark.planet.rawValue), material: .engraving,
                        name: Connections.planetPart(mark.planet, "synodic scale")))
        }
        let stone = try meshes.add(SphereShape.cabochon(diameter: FrontDialLayout.stoneDiameter, height: FrontDialLayout.stoneHeight))
        stones = Dictionary(uniqueKeysWithValues: Planet.Name.allCases.map { planet in
            (planet, Part(mesh: stone, z: Self.ringFront, material: Self.stoneMaterial(planet),
                          name: Connections.planetPart(planet, "stone")))
        })
        oppositionStone = try meshes.add(SphereShape.cabochon(diameter: FrontDialLayout.oppositionStoneDiameter,
                                                                    height: FrontDialLayout.oppositionStoneHeight))
        dragonHand = Part(mesh: try meshes.add(PointerShape.dragonHandMesh()), z: Self.dragonMiddle, material: .darkPaleBronze,
                          name: "Dragon Hand")
        sunPointer = Part(mesh: try meshes.add(PointerShape.frontMesh(FrontDialLayout.sunPointer)), z: Self.sunMiddle,
                          material: .darkPaleBronze, name: "true Sun pointer")
        sunSphere = Part(mesh: try meshes.add(SphereShape.mesh(radius: FrontDialLayout.sunSphereDiameter / 2)),
                         z: Self.sunSphereMiddle, material: .gold, name: "little golden sphere")
        sunRays = Part(mesh: try meshes.add(SunRaysShape.mesh(thickness: FrontDialLayout.sunPointer.thickness)),
                       z: Self.sunRaysMiddle, material: .gold, name: Connections.sunRays)
        moonPointer = Part(mesh: try meshes.add(PointerShape.frontMesh(FrontDialLayout.moonPointer)), z: Self.moonMiddle,
                           material: .darkBronze, name: "Moon pointer")
        lunarDayPointer = try Dictionary(uniqueKeysWithValues: [false, true].map { dragonHand in
            (dragonHand, Part(mesh: try meshes.add(PointerShape.lunarDayMesh(hub: FrontDialLayout.lunarDayHub(dragonHand: dragonHand))),
                              z: Self.lunarDayMiddle, material: .darkPaleBronze, name: "lunar-day pointer"))
        })
        // The arbor runs up to the cylinder's inside face; its squared end goes on through the
        // disc's squared hole [W2006 p.328].
        let arborFrom = Self.arborBack, arborTo = Self.cylinderBack
        arbor = Part(mesh: try meshes.add(ShaftShape.mesh(radius: BackLayout.centralArborRadius, length: arborTo - arborFrom)),
                     z: (arborFrom + arborTo) / 2, material: .bronze, name: "central arbor")
        let endLength = FrontDialLayout.moonCylinderDiscThickness + Self.arborProud
        arborEnd = Part(mesh: try meshes.add(MoonCylinderShape.squaredEnd(length: endLength)), z: Self.cylinderBack + endLength / 2,
                        material: .bronze, name: "central arbor")
        halfSphere = try meshes.add(SphereShape.hemisphere(radius: FrontDialLayout.moonSphereDiameter / 2))
        // The dome's rim stands on its collar, a ring as thick as the shell; its post reaches
        // down past the collar to the arbor's end.
        let collar = FrontDialLayout.earthDomeCollar
        earthDome = try meshes.add(SphereShape.dome(radius: FrontDialLayout.earthDomeRadius, height: FrontDialLayout.earthDomeHeight,
                                                         shell: FrontDialLayout.earthDomeShell,
                                                         postRadius: FrontDialLayout.earthDomePostRadius,
                                                         postBase: -(collar - Self.arborProud), collar: collar))
        moonCylinder = try Dictionary(uniqueKeysWithValues: Self.cylinders.map { ($0, try meshes.add(MoonCylinderShape.mesh($0))) })
        moonSpacer = try meshes.add(MoonCylinderShape.spacer())
        unitTube = try Dictionary(uniqueKeysWithValues: [FrontGearLayout.Tube.meanSun, .nodes].map {
            ($0, try meshes.add(RingShape.mesh(inner: FrontGearLayout.tubeBore($0), outer: FrontGearLayout.tubeRadius($0), thickness: 1)))
        })
        let b0Spec = FrontGearing.gear("b0").spec
        b0 = Part(mesh: try meshes.add(GearShape.mesh(for: b0Spec, spokes: nil, bore: Self.b0Bore)), z: Self.b0Middle(.arborBehind), material: .paleBronze,  // its depth when drawn is the arrangement's (`items`)
                  name: "b0")
        q1 = try meshes.add(CrownGearShape.mesh(for: FrontGearing.q1, faceWidth: FrontDialLayout.q1FaceWidth))
        // q1's teeth stand on its front: only its back, where its axle leaves, can carry a label,
        // clear of the thicker of the two arbors.
        var q1Face = GearLabels.Face(mesh: q1, spec: FrontGearing.q1, radius: FrontGearing.q1.tipRadius, clearOf: FrontDialLayout.phaseRodRadius)
        q1Face.faces = [true]
        // b0 sits on the end of the mean Sun's tube, which reaches its middle: its label keeps
        // clear of the tube (step 32).
        var faces = [GearLabels.Face(mesh: b0.mesh, spec: b0Spec, outline: GearShape.outline(for: b0Spec, spokes: nil, bore: Self.b0Bore),
                                     clearOf: FrontGearLayout.tubeRadius(.meanSun)),
                     q1Face]
        typealias A = MoonPhaseAnomaly
        var gears: [String: MeshHandle] = [:]
        // The slot gear's label keeps clear of the stud's lower length too, which stands off the
        // gear's axis by up to the widest offset and covers that much of its lower face.
        let widest = A.pinDistance / Double(ReconstructionOptions.sunDistanceRange.lowerBound)
        for (spec, bore, clearOf) in [(A.inputGearSpec, Self.b0Bore, FrontGearLayout.tubeRadius(.meanSun)),
                                      (A.pinGearSpec, A.bore, A.studRadius), (A.slotGearSpec, A.bore, A.studRadius + widest)] {
            let outline = spec.label == A.slotGear
                ? GearShape.outline(for: spec, slot: A.slot, width: A.slotWidth, bore: bore)
                : GearShape.outline(for: spec, spokes: nil, bore: bore)
            let mesh = try meshes.add(Extrusion.mesh(of: outline, thickness: spec.thickness))
            gears[spec.label] = mesh
            faces.append(GearLabels.Face(mesh: mesh, spec: spec, outline: outline, clearOf: clearOf))
        }
        anomalyGears = gears
        gearFaces = faces
        anomalyPin = try meshes.add(ShaftShape.mesh(radius: A.pinRadius, length: Self.anomalyPinSpan.upperBound - Self.anomalyPinSpan.lowerBound))
        anomalyStudLower = try meshes.add(ShaftShape.mesh(radius: A.studRadius, length: Self.anomalyStudStep - Self.anomalyStudBottom))
        anomalyStudUpper = try Dictionary(uniqueKeysWithValues: Self.cylinders.map {
            ($0, try meshes.add(ShaftShape.mesh(radius: A.studRadius, length: Self.anomalyStudTop($0) - Self.anomalyStudStep)))
        })
        anomalyBridge = try meshes.add(PlateShape.mesh(minX: -A.bridgeHalfWidth, maxX: A.bridgeHalfWidth, minY: A.bridgeAlong.lowerBound,
                                                            maxY: A.bridgeAlong.upperBound, thickness: A.bridgeThickness))
        let axle = FrontDialLayout.phaseAxleSpan
        phaseAxle = try Dictionary(uniqueKeysWithValues: Self.cylinders.map {
            ($0, try meshes.add(ShaftShape.mesh(radius: FrontDialLayout.phaseAxleRadius($0), length: axle.upperBound - axle.lowerBound)))
        })
    }

    /// A tube from `from` to `to` along the central axis, stretched from one millimeter.
    private func tube(_ tube: FrontGearLayout.Tube, from: Double, to: Double) -> ScenePart {
        var place = Self.turned(dials: 0, z: (from + to) / 2)
        place.columns.2 *= Float(to - from)
        return ScenePart(DrawItem(mesh: unitTube[tube]!, transform: place, material: .paleBronze), Connections.tube(tube))
    }

    /// A part placed by `transform`, drawn in its own material: `mesh` replaces its mesh and
    /// `name` its name (the opposition stones, the phase sphere's halves), `material` its material
    /// (the phase sphere's halves).
    private func draw(_ part: Part, _ transform: Transform, mesh: MeshHandle? = nil, material: Material? = nil,
                      name: String? = nil) -> ScenePart {
        ScenePart(DrawItem(mesh: mesh ?? part.mesh, transform: transform, material: material ?? part.material), name ?? part.name)
    }

    /// The plate round the dial, the zodiac and the calendar ring: drawn with the front plate.
    func plateItems(at moment: Moment, options: ReconstructionOptions, lettering: LetteringLanguage = .greek) -> [ScenePart] {
        let dials = FrontDials(at: moment, options: options)
        let kind = options.calendarRing
        var items = (plate + zodiac[lettering]! + sinkFloor[kind]!).map { draw($0, Self.turned(dials: 0, z: $0.z)) }
        items += ([ring] + ringEngraving[kind]![lettering]!).map { draw($0, Self.turned(dials: dials.calendarRing, z: $0.z)) }
        let pegAt = FrontDialLayout.pegOnRing
        items.append(draw(peg, Self.turned(dials: dials.calendarRing, z: peg.z, out: pegAt.y)))
        return items
    }

    /// The display's rings and everything resting on them: drawn with the ring display, so hiding
    /// it shows the gearing and leaves nothing floating.
    func displayItems(at moment: Moment, options: ReconstructionOptions, lettering: LetteringLanguage = .greek) -> [ScenePart] {
        let dials = FrontDials(at: moment, options: options)
        var items: [ScenePart] = []
        items.append(draw(dateRing, Self.turned(dials: dials.datePointer, z: dateRing.z)))
        items.append(draw(sunRing, Self.turned(dials: dials.sunPointer, z: sunRing.z)))
        if dials.dragonHand != nil {
            items.append(draw(eclipseLimits, Self.turned(dials: dials.sunPointer, z: eclipseLimits.z)))
        }
        let age = ageOfTheMoon[lettering]!
        items.append(draw(age, Self.turned(dials: dials.sunPointer, z: age.z)))
        for planet in Planet.Name.allCases {
            let ring = planetRings[planet]!
            items.append(draw(ring, Self.turned(dials: dials.planets[planet]!, z: ring.z)))
        }
        for (mark, part) in synodicMarks {
            let at = dials.planets[mark.planet]! + SynodicScale.degrees(mark, options: options)
            items.append(draw(part, Self.turned(dials: at, z: part.z)))
        }
        // The Date pointer's riser stands on the middle of the open Date ring, so it rests wholly on the
        // ring (`dateRiserOut`).
        items += [
            draw(datePointer, Self.turned(dials: dials.datePointer, z: datePointer.z)),
            draw(dateRiser, Self.turned(dials: dials.datePointer, z: dateRiser.z, out: Self.dateRiserOut)),
            draw(sunPointer, Self.turned(dials: dials.sunPointer, z: sunPointer.z)),
            draw(sunPost, Self.turned(dials: dials.sunPointer, z: sunPost.z, out: FrontDialLayout.sunSphereRadiusOut)),
            draw(sunSphere, Self.turned(dials: dials.sunPointer, z: sunSphere.z, out: FrontDialLayout.sunSphereRadiusOut)),
            draw(sunRays, Self.turned(dials: dials.sunPointer, z: sunRays.z, out: FrontDialLayout.sunSphereRadiusOut)),
        ]
        // The stones lie on their rings; each opposition stone half way round from its planet's.
        for planet in Planet.Name.allCases {
            let stone = stones[planet]!
            let direction = dials.planets[planet]!, out = FrontDialLayout.stoneRadiusOut(planet)
            items.append(draw(stone, Self.turned(dials: direction, z: stone.z, out: out)))
            if FrontDialLayout.hasOppositionStone(planet) {
                items.append(draw(stone, Self.turned(dials: direction + 180, z: stone.z, out: out), mesh: oppositionStone,
                                  name: Connections.planetPart(planet, "opposition stone")))
            }
        }
        return items
    }

    /// The Earth's dome on its collar, standing on the Moon phase cylinder's face and lifted with
    /// it: drawn with its own plates entry (`Plate.earthDome`), so hiding it shows q1 where it
    /// comes through the disc; drawn only with the cylinder, so it never floats. The dome's own frame has z = 0 at its rim, the collar's top.
    func domeItems(at moment: Moment, options: ReconstructionOptions) -> [ScenePart] {
        let dials = FrontDials(at: moment, options: options)
        let lift = Self.lifts(lunarDay: dials.lunarDayPointer != nil, dragonHand: dials.dragonHand != nil).moon
        let rim = Self.cylinderFront + lift + FrontDialLayout.earthDomeCollar
        return [ScenePart(DrawItem(mesh: earthDome, transform: Self.turned(dials: dials.moonPointer, z: rim),
                                   material: .paleBronze), "Earth's dome")]
    }

    /// The Moon phase cylinder on the arbor's squared end, and the spacer on its back: drawn with
    /// its own plates entry (`Plate.moonCylinder`), so hiding it shows b0 and the phase gearing
    /// under the disc (owner, 2026-12-15).
    func cylinderItems(at moment: Moment, options: ReconstructionOptions) -> [ScenePart] {
        let dials = FrontDials(at: moment, options: options)
        let lift = Self.lifts(lunarDay: dials.lunarDayPointer != nil, dragonHand: dials.dragonHand != nil).moon
        let cylinder = Self.turned(dials: dials.moonPointer, z: Self.cylinderBack + lift)
        return [ScenePart(DrawItem(mesh: moonCylinder[options.moonCylinder]!, transform: cylinder, material: .bronze), "Moon phase cylinder"),
                ScenePart(DrawItem(mesh: moonSpacer, transform: cylinder, material: .bronze), "Moon phase cylinder spacer")]
    }

    /// Each planet's stone [F2021-SI §2.3.2].
    static func stoneMaterial(_ planet: Planet.Name) -> Material {
        switch planet {
        case .mercury: .turquoise
        case .venus: .lapisLazuli
        case .mars: .redOnyx
        case .jupiter: .whiteCrystal
        case .saturn: .obsidian
        }
    }

    /// The parts on the central arbor and tubes: drawn always, as the back pointers are.
    func items(at moment: Moment, options: ReconstructionOptions) -> [ScenePart] {
        let dials = FrontDials(at: moment, options: options)
        let lifts = Self.lifts(lunarDay: dials.lunarDayPointer != nil, dragonHand: dials.dragonHand != nil)
        let lift = lifts.moon
        // With the rod on the front the sphere's arbor, q1 and b0 stand higher than the disc's
        // inside face (`FrontDialLayout.phaseAxleRise`).
        let kind = options.moonCylinder, axleMiddle = Self.phaseAxleMiddle(kind) + lift
        var items: [ScenePart] = []
        if let lunarDay = dials.lunarDayPointer {
            let pointer = lunarDayPointer[options.dragonHand]!
            items.append(draw(pointer, Self.turned(dials: lunarDay, z: pointer.z)))
        }
        if let hand = dials.dragonHand {
            items.append(draw(dragonHand, Self.turned(dials: hand, z: dragonHand.z + lifts.dragonHand)))
        }
        items.append(draw(moonPointer, Self.turned(dials: dials.moonPointer, z: moonPointer.z + lift)))
        // The central arbor reaches the cylinder, so it rises with the lift: stretched along z.
        // Its squared end turns with the cylinder.
        var arborPlace = Self.turned(dials: 0, z: arbor.z + lift / 2)
        arborPlace.columns.2 *= Float((Self.cylinderBack + lift - Self.arborBack) / (Self.cylinderBack - Self.arborBack))
        items.append(draw(arbor, arborPlace))
        items.append(draw(arborEnd, Self.turned(dials: dials.moonPointer, z: arborEnd.z + lift)))
        // The mean Sun's tube reaches b0 inside the Moon phase cylinder; the nodes' reaches the Dragon Hand.
        let anomaly = MoonPhaseAnomaly.position(at: moment, options: options)
        let tubeEnd = anomaly == nil ? Self.b0Middle(kind) : Self.phaseAxleMiddle(kind) - MoonPhaseAnomaly.pinGearBelowAxle
        items.append(tube(.meanSun, from: FrontGearLayout.tubeStart(.meanSun), to: tubeEnd + lift))
        if dials.dragonHand != nil {
            let handBack = Self.dragonMiddle + lifts.dragonHand - FrontDialLayout.dragonHand.thickness / 2
            items.append(tube(.nodes, from: FrontGearLayout.tubeStart(.nodes), to: handBack))
        }
        // The phase sphere's axle along the pointer, from q1 out to the sphere's center: the
        // shaft's own z turned to lie along the pointer (+y). Behind the disc it is a thin arbor;
        // on the front, the rod from under the dome, pale as every hypothetical part.
        // Under Carman & Di Cocco's gearing q1 stands nearer the center, and the axle is
        // stretched along its length to pass through it and stand out of its back
        // (`MoonPhaseAnomaly.arborTip`), so its end isn't in one plane with q1's back.
        let built = FrontDialLayout.phaseAxleSpan
        let tip = MoonPhaseAnomaly.q1Out - FrontGearing.q1.thickness / 2 - MoonPhaseAnomaly.arborTip
        let span = (anomaly == nil ? built.lowerBound : tip)...built.upperBound
        var axlePlace = Self.turned(dials: dials.moonPointer, z: axleMiddle, out: (span.lowerBound + span.upperBound) / 2)
            * Transform(turn: -.pi / 2, about: [1, 0, 0])
        axlePlace.columns.2 *= Float((span.upperBound - span.lowerBound) / (built.upperBound - built.lowerBound))
        items.append(ScenePart(DrawItem(mesh: phaseAxle[kind]!, transform: axlePlace, material: kind == .rodOnFront ? .paleBronze : .bronze),
                               kind == .rodOnFront ? Connections.phaseRod : "Moon phase sphere arbor"))
        if let anomaly {
            // Carman & Di Cocco's gears in the cylinder's frame (`MoonPhaseAnomaly`): each at
            // its place right of the pointer and along it, a depth below the arbor, turned from
            // the pointer's direction.
            typealias A = MoonPhaseAnomaly
            func place(_ at: PlanePoint, below: Double, turned degrees: Double = 0) -> Transform {
                var shift = Transform.identity
                shift.columns.3 = SIMD4(Float(at.x), Float(at.y), 0, 1)
                return Self.turned(dials: dials.moonPointer, z: axleMiddle - below) * shift * Self.turned(dials: degrees, z: 0)
            }
            func add(_ mesh: MeshHandle, _ name: String, _ transform: Transform) {
                items.append(ScenePart(DrawItem(mesh: mesh, transform: transform, material: .paleBronze), name))
            }
            let center = PlanePoint(x: 0, y: 0), slotAxis = PlanePoint(x: 0, y: A.axisOut)
            add(anomalyGears[A.inputGear]!, A.inputGear, place(center, below: A.pinGearBelowAxle, turned: anomaly.inputGear))
            add(anomalyGears[A.pinGear]!, A.pinGear, place(anomaly.pinGearAxis, below: A.pinGearBelowAxle, turned: anomaly.pinGear))
            add(anomalyGears[A.slotGear]!, A.slotGear, place(slotAxis, below: A.slotGearBelowAxle, turned: anomaly.slotGear))
            let pin = Self.anomalyPinSpan
            add(anomalyPin, A.pin, place(anomaly.pin, below: -(pin.lowerBound + pin.upperBound) / 2))
            let step = Self.anomalyStudStep, top = Self.anomalyStudTop(kind)
            add(anomalyStudUpper[kind]!, A.stud, place(slotAxis, below: -(step + top) / 2))
            add(anomalyStudLower, A.stud, place(anomaly.pinGearAxis, below: -(step + Self.anomalyStudBottom) / 2))
            if kind == .arborBehind { add(anomalyBridge, A.bridge, place(center, below: Self.anomalyBridgeBelowAxle)) }
            // q1 in the same hole, turned round: its teeth towards the sphere, in the slot gear's.
            let axle = Self.turned(dials: dials.moonPointer, z: axleMiddle, out: A.q1Out)
            let alongPointer = Transform(turn: -.pi / 2, about: [1, 0, 0])
            let spin = Transform(turn: Float(anomaly.q1Spin * .pi / 180), about: [0, 0, 1])
            items.append(ScenePart(DrawItem(mesh: q1, transform: axle * alongPointer * spin, material: .bronze), "q1"))
        } else {
            // b0 turns with b1, its bar fixed to Spoke D (`FrontGearAngles`). q1 turns in the
            // cylinder's rectangular hole on the sphere's arbor, its teeth towards the center, turned a
            // quarter turn about x so its own axis lies along the pointer.
            let b0Degrees = FrontGearAngles.angle(of: "b0", at: moment, options: options) * 180 / .pi
            items.append(draw(b0, Self.turned(dials: b0Degrees, z: Self.b0Middle(kind) + lift)))
            let axle = Self.turned(dials: dials.moonPointer, z: axleMiddle, out: FrontDialLayout.q1Out)
            let alongPointer = Transform(turn: .pi / 2, about: [1, 0, 0])
            let spin = Transform(turn: Float(Self.q1Spin(b0: b0Degrees, moonPointer: dials.moonPointer) * .pi / 180),
                                                about: [0, 0, 1])
            items.append(ScenePart(DrawItem(mesh: q1, transform: axle * alongPointer * spin, material: .bronze), "q1"))
        }
        // The phase sphere: two half spheres back to back across the plane along the pointer. Its
        // dark half faces the front at new moon; it turns about the pointer by the phase, the
        // silver half coming round from the side towards the Sun, anticlockwise of the Moon.
        let sphere = Self.turned(dials: dials.moonPointer, z: axleMiddle, out: FrontDialLayout.moonSphereRadiusOut)
        let phase = Transform(turn: Float(dials.moonPhase * .pi / 180), about: [0, 1, 0])
        let silverDown = Transform(turn: .pi, about: [0, 1, 0])  // the dome on −z: towards the back at phase 0
        items.append(draw(moonPointer, sphere * phase * silverDown, mesh: halfSphere, material: .silver, name: "Moon phase sphere"))
        items.append(draw(moonPointer, sphere * phase, mesh: halfSphere, material: .phaseDark, name: "Moon phase sphere"))
        return items
    }

    /// q1's turn about its own axis, degrees counterclockwise seen from its teeth: set by b0's teeth.
    /// Its tooth nearest b0 stands at the pointer's direction plus this turn, so it sits in a gap of
    /// b0's (half of b0's 18° pitch from a tip) when the turn is b0's angle less the pointer's plus
    /// 9°. As the pointer turns against b0, q1 turns as far (20 teeth each), and the sphere with it:
    /// by the Moon's phase, which is the Moon pointer's angle from the mean Sun's.
    static func q1Spin(b0: Double, moonPointer: Double) -> Double {
        let halfTooth = 180.0 / Double(FrontGearing.gear("b0").spec.teeth)
        return b0 - moonPointer + halfTooth
    }

    /// A part drawn along +y unturned, moved `out` millimeters along it and to depth `z`, then
    /// turned about the dial's center to `degrees` clockwise from 12 seen from the front.
    static func turned(dials degrees: Double, z: Double, out: Double = 0) -> Transform {
        var shift = Transform.identity
        shift.columns.3 = SIMD4(0, Float(out), 0, 1)
        return MechanismScene.placed(SIMD3(0, 0, Float(z)), turnedBy: degrees * .pi / 180) * shift
    }
}
