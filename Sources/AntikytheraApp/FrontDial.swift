import Geometry
import Mechanism
import Renderer
import simd

/// The front dial in 3D, placed for a moment, in three groups: with the front plate, the Dial
/// Plate round the dial with the zodiac engraved on it and the sink's drilled floor, and the
/// calendar ring turned in its sink with its peg in a hole (`plateItems`); with the ring display
/// (`Plate.display`), the 2021 display's discs and everything resting on them: the planets'
/// stones, the eclipse-limit triangles, the Date pointer and the Sun's pointer on their posts, the
/// golden sphere (`displayItems`); and always, the parts on the central arbor and tubes: the Moon
/// pointer and phase sphere, the lunar-day pointer, the Dragon Hand, b0 and q1 (`items`). Where
/// each turns to comes from Mechanism (`FrontDials`); this only draws them.
///
/// Depths, back to front, all chosen (step 6b) but the sink's: the Dial Plate, its front face
/// flush with the calendar ring's and the Date ring's. The display's rings step forward from the
/// outside in, each a disc's thickness in front of the last: the Date's deepest, then Saturn's,
/// Jupiter's and Mars's, then the true Sun's, then Venus's and Mercury's. Each ring is a whole
/// disc fixed to the end of its own output tube, its hole round the tube inside it (step 8e:
/// F2021-SI says only that each ring is "turned by" its tube). The outer tubes are the shorter
/// ones, so each disc's tube ends behind the discs in front of it. Each planet's stone sits on its
/// ring's face, so the pointers start a stone's height above the frontmost ring (`stackBase`).
/// Above that, a gap apart: the Date pointer on a post at its inner end, on the Date ring; the
/// Sun's pointer on a post under the golden sphere, on the Sun's ring ("the true Sun ring has a
/// little golden sphere with pointer" [F2021 Fig. 7]); then the parts that turn on the central
/// axis and so pass over the Sun's post: with the 354 ring the lunar-day pointer, with the Dragon
/// Hand the hand, then the Moon pointer carrying the phase sphere. With either optional pointer the
/// Moon's parts are lifted until b0 clears its hub by a gap (`lifts`), so the default stack is
/// unchanged by either.
@MainActor
struct FrontDial {
    static let plateFront = FrontLayout.plateMiddle + FrontLayout.plateThickness / 2
    static let plateBack = FrontLayout.plateMiddle - FrontLayout.plateThickness / 2
    static let gap = 0.3  // chosen: not published (step 6b), as on the back

    /// The engraving's middle, so it stands 0.05 mm proud of the front face, as on the back.
    static let engravingMiddle = plateFront + BackDialPointers.engravingDepth / 2 - 0.01  // chosen (step 6b)

    /// The display's discs, outermost first, in `FrontLayout.rings`' order from the outside in.
    static let displayOrder = ["date", "saturn", "jupiter", "mars", "sun", "venus", "mercury"]
    static let discThickness = 0.3  // chosen (step 6b)
    /// The middle of the display disc of ring `name`.
    static func discMiddle(_ name: String) -> Double {
        plateFront - discThickness / 2 + Double(displayOrder.firstIndex(of: name)!) * discThickness
    }
    /// The output tube each display disc is fixed on (step 8e).
    static func tubeRadius(ofDisc name: String) -> Double {
        switch name {
        case "date": CircularPlateLayout.tubeRadius(.date)
        case "saturn": CircularPlateLayout.tubeRadius(.saturn)
        case "jupiter": CircularPlateLayout.tubeRadius(.jupiter)
        case "mars": CircularPlateLayout.tubeRadius(.mars)
        case "sun": CircularPlateLayout.tubeRadius(.trueSun)
        case "venus": FrontGearLayout.tubeRadius(.venus)
        case "mercury": FrontGearLayout.tubeRadius(.mercury)
        default: preconditionFailure("FrontDial: no display disc \(name)")
        }
    }
    /// The outside of whatever passes through a disc's hole: the next disc's tube, or for
    /// Mercury's, the nodes' tube (the widest of the mean Sun's, the nodes' and the Moon's arbor).
    static func passingThrough(disc name: String) -> Double {
        let next = displayOrder.firstIndex(of: name)! + 1
        return next < displayOrder.count ? tubeRadius(ofDisc: displayOrder[next]) : FrontGearLayout.tubeRadius(.nodes)
    }
    /// A disc's central hole: clear of what passes through it, inside its own tube's bore.
    static func discHole(_ name: String) -> Double {
        passingThrough(disc: name) + FrontDialLayout.displayClearance
    }
    /// The central Moon arbor, out through the tubes to the Moon pointer.
    static let moonArborRadius = 1.5      // chosen (step 6b)

    static let displayFront = plateFront + Double(displayOrder.count - 1) * discThickness
    /// The top of the highest stone, Mercury's on the frontmost ring: the pointers start above it.
    static let stackBase = displayFront + FrontDialLayout.stoneHeight
    static var dateMiddle: Double { stackBase + gap + FrontDialLayout.datePointer.thickness / 2 }
    static var sunMiddle: Double {
        dateMiddle + FrontDialLayout.datePointer.thickness / 2 + gap + FrontDialLayout.sunPointer.thickness / 2
    }
    static var sunSphereMiddle: Double { sunMiddle + FrontDialLayout.sunPointer.thickness / 2 + FrontDialLayout.sunSphereDiameter / 2 }
    static var moonMiddle: Double {
        sunSphereTop + gap + FrontDialLayout.moonPointer.thickness / 2
    }
    static var moonSphereMiddle: Double { moonMiddle + FrontDialLayout.moonPointer.thickness / 2 + FrontDialLayout.moonSphereDiameter / 2 }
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
    /// How far the Moon's parts are lifted when the Dragon Hand is drawn.
    static let dragonLift = FrontDialLayout.dragonHand.thickness + gap

    /// q1, the phase device's crown gear, sits in the Moon pointer with its axle along it at the
    /// pointer's middle [W2006], its teeth facing the center across a band `q1FaceWidth` wide; b0
    /// on the mean Sun's tube meshes them below the axle, at the band's middle height (step 7c).
    static let q1FaceWidth = 1.0  // chosen: not published (step 7c)
    static var b0BelowMoon: Double { FrontGearing.q1.tipRadius - q1FaceWidth / 2 }
    static var b0Middle: Double { moonMiddle - b0BelowMoon }
    /// q1's axle stands out from the center so its teeth's middle meets b0's pitch circle.
    static var q1Out: Double {
        FrontGearing.gear("b0").spec.pitchRadius + FrontGearing.q1.thickness / 2 + FrontGearing.q1.module
    }

    /// How far the optional pointers lift what lies above them: the Dragon Hand by the lunar-day
    /// pointer's room; the Moon's parts (pointer, phase sphere, b0, q1) until b0, the lowest of
    /// them at the center, is a gap clear of the highest optional pointer's hub.
    static func lifts(lunarDay: Bool, dragonHand: Bool) -> (dragonHand: Double, moon: Double) {
        let lunar = lunarDay ? lunarLift : 0
        var hubsTop: Double?
        if lunarDay { hubsTop = lunarDayMiddle + FrontDialLayout.lunarDayPointer.thickness / 2 }
        if dragonHand { hubsTop = dragonMiddle + lunar + FrontDialLayout.dragonHand.thickness / 2 }
        guard let top = hubsTop else { return (lunar, 0) }
        let b0Bottom = b0Middle - FrontGearing.gear("b0").spec.thickness / 2
        return (lunar, max(0, top + gap - b0Bottom))
    }
    /// The eclipse-limit triangles, engraved on the true Sun's ring's face, standing 0.05 mm proud
    /// as the plates' engraving does.
    static var limitsMiddle: Double {
        discMiddle("sun") + discThickness / 2 + BackDialPointers.engravingDepth / 2 - 0.01  // chosen (step 7b)
    }

    private struct Part {
        let mesh: MeshHandle
        let z: Double
        let material: Material
        let evidence: Evidence
    }

    /// Fixed on the plate: the plate round the dial, the zodiac band, the sink's floor, the zodiac's engraving.
    private let plate: [Part]
    /// For each kind of ring, the sink's drilled floor, fixed on the plate.
    private let sinkFloor: [ReconstructionOptions.CalendarRingKind: Part]
    /// Turning with the calendar ring: the ring and, for each kind, its engraving; its peg (placed
    /// at `pegOnRing`).
    private let ring: Part
    private let ringEngraving: [ReconstructionOptions.CalendarRingKind: Part]
    private let peg: Part
    /// The display's discs, the Date's and the Sun's, each turning with its pointer; the planets',
    /// each turning with its stone; the eclipse-limit triangles on the Sun's ring.
    private let dateDisc: Part, sunDisc: Part
    private let planetDiscs: [Planet.Name: Part]
    private let eclipseLimits: Part
    /// Each planet's stone on its ring and, for the superior planets, the small opposition stone.
    private let stones: [Planet.Name: Part]
    private let oppositionStone: MeshHandle
    private let dragonHand: Part
    /// The pointers, the Date's and the Sun's each with a post joining it to its disc, the
    /// golden sphere, the Moon pointer, the phase sphere's two halves, and the central arbor.
    private let datePointer: Part, dateRiser: Part, sunPointer: Part, sunPost: Part
    private let sunSphere: Part
    private let moonPointer: Part, arbor: Part
    /// The lunar-day pointer, with the 354 ring only. Its train and shaft aren't drawn (step 7c),
    /// so its hub stands round the central tubes held by nothing drawn: a known limit.
    private let lunarDayPointer: Part
    /// The mean Sun's tube, from its bar to b0, and the nodes' from its 48 to the Dragon Hand: one
    /// millimeter long, stretched to reach (they rise with the lifts).
    private let unitTube: [FrontGearLayout.Tube: MeshHandle]
    /// b0 on the mean Sun's tube and q1 in the Moon pointer, with the 2021 phase gearing only.
    private let b0: Part, q1: MeshHandle
    private let halfSphere: MeshHandle

    init(renderer: FrameRenderer) throws {
        let t = FrontLayout.plateThickness, sink = FrontDialLayout.ringThickness
        let rect = FrontLayout.dialPlate
        let engraving = BackDialPointers.engravingWidth, depth = BackDialPointers.engravingDepth
        plate = [
            Part(mesh: try renderer.upload(PlateShape.mesh(minX: rect.minX, maxX: rect.maxX, minY: rect.minY, maxY: rect.maxY,
                                                           thickness: t, holeRadius: FrontLayout.dialRadius)),
                 z: FrontLayout.plateMiddle, material: .bronze, evidence: Evidence.part(.dialPlate)),
            Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontLayout.dialPlateHole, outer: FrontLayout.calendarInner, thickness: t)),
                 z: FrontLayout.plateMiddle, material: .bronze, evidence: Evidence.part(.dialPlate)),
            Part(mesh: try renderer.upload(FrontScalesShape.zodiac(width: engraving, depth: depth)),
                 z: Self.engravingMiddle, material: .engraving, evidence: Evidence.part(.dialPlate)),
        ]
        var floors: [ReconstructionOptions.CalendarRingKind: Part] = [:]
        var engravings: [ReconstructionOptions.CalendarRingKind: Part] = [:]
        for kind in [ReconstructionOptions.CalendarRingKind.egyptian365, .lunar354] {
            floors[kind] = Part(mesh: try renderer.upload(RingShape.drilled(inner: FrontLayout.calendarInner, outer: FrontLayout.dialRadius,
                                                                            thickness: t - sink, holeCircle: FrontLayout.holeCircleRadius,
                                                                            holeDegrees: FrontDialLayout.holeDegrees(kind),
                                                                            holeDiameter: FrontDialLayout.holeDiameter)),
                                z: Self.plateBack + (t - sink) / 2, material: .bronze, evidence: Evidence.part(.dialPlate))
            engravings[kind] = Part(mesh: try renderer.upload(FrontScalesShape.calendar(kind, width: engraving, depth: depth)),
                                    z: Self.engravingMiddle, material: .engraving, evidence: Evidence.part(.calendarRing))
        }
        sinkFloor = floors
        ringEngraving = engravings
        let c = FrontDialLayout.ringClearance
        ring = Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontLayout.calendarInner + c, outer: FrontLayout.dialRadius - c,
                                                             thickness: sink)),
                    z: Self.plateFront - sink / 2, material: .bronze, evidence: Evidence.part(.calendarRing))
        peg = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontDialLayout.pegDiameter / 2, length: t - sink)),
                   z: Self.plateBack + (t - sink) / 2, material: .bronze, evidence: Evidence.part(.calendarRingPeg))

        let date = FrontLayout.ring("date"), sun = FrontLayout.ring("sun")
        let edge = FrontDialLayout.displayClearance
        dateDisc = Part(mesh: try renderer.upload(RingShape.mesh(inner: Self.discHole("date"), outer: date.outerRadius - edge,
                                                                  thickness: Self.discThickness)),
                        z: Self.discMiddle("date"), material: .bronze, evidence: Evidence.part(.datePointer))
        datePointer = Part(mesh: try renderer.upload(PointerShape.frontMesh(FrontDialLayout.datePointer)), z: Self.dateMiddle,
                           material: .darkBronze, evidence: Evidence.part(.datePointer))
        // The Date pointer stands above the whole stack of discs and stones, to clear the planets':
        // a post under its inner end holds it on the Date disc.
        let riserFrom = Self.discMiddle("date") + Self.discThickness / 2
        let riserTo = Self.dateMiddle - FrontDialLayout.datePointer.thickness / 2
        dateRiser = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontDialLayout.datePointer.width / 2, length: riserTo - riserFrom)),
                         z: (riserFrom + riserTo) / 2, material: .darkBronze, evidence: Evidence.part(.datePointer))
        sunDisc = Part(mesh: try renderer.upload(RingShape.mesh(inner: Self.discHole("sun"), outer: sun.outerRadius,
                                                                 thickness: Self.discThickness)),
                       z: Self.discMiddle("sun"), material: .paleBronze, evidence: Evidence.part(.trueSun))
        // The Sun's pointer stands over the Date pointer: a post under the golden sphere holds it
        // on the Sun's disc (step 8e, chosen). Gray, as the pointer: hypothetical.
        let postFrom = Self.discMiddle("sun") + Self.discThickness / 2
        let postTo = Self.sunMiddle - FrontDialLayout.sunPointer.thickness / 2
        sunPost = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontDialLayout.sunPointer.width / 2, length: postTo - postFrom)),
                       z: (postFrom + postTo) / 2, material: .darkPaleBronze, evidence: Evidence.part(.trueSun))
        planetDiscs = try Dictionary(uniqueKeysWithValues: Planet.Name.allCases.map { planet in
            let ring = FrontLayout.ring(planet.rawValue)
            return (planet, Part(mesh: try renderer.upload(RingShape.mesh(inner: Self.discHole(planet.rawValue), outer: ring.outerRadius,
                                                                          thickness: Self.discThickness)),
                                 z: Self.discMiddle(planet.rawValue), material: .paleBronze, evidence: Evidence.part(.planetRing)))
        })
        eclipseLimits = Part(mesh: try renderer.upload(FrontScalesShape.eclipseLimits(depth: BackDialPointers.engravingDepth)),
                             z: Self.limitsMiddle, material: .engraving, evidence: Evidence.part(.trueSun))
        let stone = try renderer.upload(SphereShape.cabochon(diameter: FrontDialLayout.stoneDiameter, height: FrontDialLayout.stoneHeight))
        stones = Dictionary(uniqueKeysWithValues: Planet.Name.allCases.map { planet in
            (planet, Part(mesh: stone, z: Self.discMiddle(planet.rawValue) + Self.discThickness / 2, material: Self.stoneMaterial(planet),
                          evidence: Evidence.part(.planetRing)))
        })
        oppositionStone = try renderer.upload(SphereShape.cabochon(diameter: FrontDialLayout.oppositionStoneDiameter,
                                                                    height: FrontDialLayout.oppositionStoneHeight))
        dragonHand = Part(mesh: try renderer.upload(PointerShape.dragonHandMesh()), z: Self.dragonMiddle, material: .darkPaleBronze,
                          evidence: Evidence.part(.dragonHand))
        sunPointer = Part(mesh: try renderer.upload(PointerShape.frontMesh(FrontDialLayout.sunPointer)), z: Self.sunMiddle,
                          material: .darkPaleBronze, evidence: Evidence.part(.trueSun))
        sunSphere = Part(mesh: try renderer.upload(SphereShape.mesh(radius: FrontDialLayout.sunSphereDiameter / 2)),
                         z: Self.sunSphereMiddle, material: .gold, evidence: Evidence.part(.trueSun))
        moonPointer = Part(mesh: try renderer.upload(PointerShape.frontMesh(FrontDialLayout.moonPointer, hubRadius: FrontDialLayout.moonHubRadius)),
                           z: Self.moonMiddle, material: .darkBronze, evidence: Evidence.part(.moonPointer))
        lunarDayPointer = Part(mesh: try renderer.upload(PointerShape.frontMesh(FrontDialLayout.lunarDayPointer,
                                                                                hubRadius: FrontDialLayout.lunarDayHubRadius)),
                               z: Self.lunarDayMiddle, material: .darkPaleBronze, evidence: Evidence.part(.lunarDayPointer))
        let arborFrom = Self.discMiddle("date"), arborTo = Self.moonMiddle
        arbor = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: Self.moonArborRadius, length: arborTo - arborFrom)),
                     z: (arborFrom + arborTo) / 2, material: .bronze, evidence: Evidence.part(.moonPointer))
        halfSphere = try renderer.upload(SphereShape.hemisphere(radius: FrontDialLayout.moonSphereDiameter / 2))
        unitTube = try Dictionary(uniqueKeysWithValues: [FrontGearLayout.Tube.meanSun, .nodes].map {
            ($0, try renderer.upload(ShaftShape.mesh(radius: FrontGearLayout.tubeRadius($0), length: 1)))
        })
        let b0Spec = FrontGearing.gear("b0").spec
        b0 = Part(mesh: try renderer.upload(GearShape.mesh(for: b0Spec, spokes: nil)), z: Self.b0Middle, material: .paleBronze,
                  evidence: Evidence.gear("b0"))
        q1 = try renderer.upload(CrownGearShape.mesh(for: FrontGearing.q1, faceWidth: Self.q1FaceWidth))
    }

    /// A tube from `from` to `to` along the central axis, stretched from one millimeter.
    private func tube(_ tube: FrontGearLayout.Tube, from: Double, to: Double) -> ScenePart {
        var place = Self.turned(dials: 0, z: (from + to) / 2)
        place.columns.2 *= Float(to - from)
        return ScenePart(DrawItem(mesh: unitTube[tube]!, transform: place, material: .paleBronze), Evidence.part(.frontGearing))
    }

    /// A part placed by `transform`, drawn in its own material: `mesh` replaces its mesh (the
    /// opposition stones), `material` its material (the phase sphere's halves).
    private func draw(_ part: Part, _ transform: simd_float4x4, mesh: MeshHandle? = nil, material: Material? = nil) -> ScenePart {
        ScenePart(DrawItem(mesh: mesh ?? part.mesh, transform: transform, material: material ?? part.material), part.evidence)
    }

    /// The plate round the dial, the zodiac and the calendar ring: drawn with the front plate.
    func plateItems(at moment: Moment, options: ReconstructionOptions) -> [ScenePart] {
        let dials = FrontDials(at: moment, options: options)
        let kind = options.calendarRing
        var items = (plate + [sinkFloor[kind]!]).map { draw($0, Self.turned(dials: 0, z: $0.z)) }
        items += [ring, ringEngraving[kind]!].map { draw($0, Self.turned(dials: dials.calendarRing, z: $0.z)) }
        let pegAt = FrontDialLayout.pegOnRing
        items.append(draw(peg, Self.turned(dials: dials.calendarRing, z: peg.z, out: pegAt.y)))
        return items
    }

    /// The display's discs and everything resting on them: drawn with the ring display, so hiding
    /// it shows the gearing and leaves nothing floating.
    func displayItems(at moment: Moment, options: ReconstructionOptions) -> [ScenePart] {
        let dials = FrontDials(at: moment, options: options)
        var items: [ScenePart] = []
        items.append(draw(dateDisc, Self.turned(dials: dials.datePointer, z: dateDisc.z)))
        items.append(draw(sunDisc, Self.turned(dials: dials.sunPointer, z: sunDisc.z)))
        if dials.dragonHand != nil {
            items.append(draw(eclipseLimits, Self.turned(dials: dials.sunPointer, z: eclipseLimits.z)))
        }
        for planet in Planet.Name.allCases {
            let disc = planetDiscs[planet]!
            items.append(draw(disc, Self.turned(dials: dials.planets[planet]!, z: disc.z)))
        }
        // The Date pointer's riser stands 0.5 mm outward of the pointer's inner end (chosen: not published).
        items += [
            draw(datePointer, Self.turned(dials: dials.datePointer, z: datePointer.z)),
            draw(dateRiser, Self.turned(dials: dials.datePointer, z: dateRiser.z, out: FrontDialLayout.datePointer.from + 0.5)),
            draw(sunPointer, Self.turned(dials: dials.sunPointer, z: sunPointer.z)),
            draw(sunPost, Self.turned(dials: dials.sunPointer, z: sunPost.z, out: FrontDialLayout.sunSphereRadiusOut)),
            draw(sunSphere, Self.turned(dials: dials.sunPointer, z: sunSphere.z, out: FrontDialLayout.sunSphereRadiusOut)),
        ]
        // The stones lie on their rings; each opposition stone half way round from its planet's.
        for planet in Planet.Name.allCases {
            let stone = stones[planet]!
            let direction = dials.planets[planet]!, out = FrontDialLayout.stoneRadiusOut(planet)
            items.append(draw(stone, Self.turned(dials: direction, z: stone.z, out: out)))
            if FrontDialLayout.hasOppositionStone(planet) {
                items.append(draw(stone, Self.turned(dials: direction + 180, z: stone.z, out: out), mesh: oppositionStone))
            }
        }
        return items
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
        var items: [ScenePart] = []
        if let lunarDay = dials.lunarDayPointer {
            items.append(draw(lunarDayPointer, Self.turned(dials: lunarDay, z: lunarDayPointer.z)))
        }
        if let hand = dials.dragonHand {
            items.append(draw(dragonHand, Self.turned(dials: hand, z: dragonHand.z + lifts.dragonHand)))
        }
        items.append(draw(moonPointer, Self.turned(dials: dials.moonPointer, z: moonPointer.z + lift)))
        // The central arbor reaches the Moon pointer, so it rises with the lift: stretched along z.
        var arborPlace = Self.turned(dials: 0, z: arbor.z + lift / 2)
        arborPlace.columns.2 *= Float((Self.moonMiddle + lift - Self.discMiddle("date")) / (Self.moonMiddle - Self.discMiddle("date")))
        items.append(draw(arbor, arborPlace))
        // The mean Sun's tube reaches b0 under the Moon pointer; the nodes' reaches the Dragon Hand.
        items.append(tube(.meanSun, from: FrontGearLayout.tubeStart(.meanSun), to: Self.b0Middle + lift))
        if dials.dragonHand != nil {
            let handBack = Self.dragonMiddle + lifts.dragonHand - FrontDialLayout.dragonHand.thickness / 2
            items.append(tube(.nodes, from: FrontGearLayout.tubeStart(.nodes), to: handBack))
        }
        if case .differential = options.moonPhase {
            // b0 turns with b1, its bar fixed to Spoke D (`FrontGearAngles`). q1 turns in the
            // pointer with the phase sphere: its axle along the pointer, its teeth towards the
            // center, turned a quarter turn about x so its own axis lies along the pointer.
            items.append(draw(b0, Self.turned(dials: FrontGearAngles.angle(of: "b0", at: moment) * 180 / .pi, z: b0.z + lift)))
            let axle = Self.turned(dials: dials.moonPointer, z: Self.moonMiddle + lift, out: Self.q1Out)
            let alongPointer = simd_float4x4(simd_quatf(angle: .pi / 2, axis: [1, 0, 0]))
            let spin = simd_float4x4(simd_quatf(angle: Float(-dials.moonPhase * .pi / 180), axis: [0, 0, 1]))
            items.append(ScenePart(DrawItem(mesh: q1, transform: axle * alongPointer * spin, material: .bronze), Evidence.gear("q1")))
        }
        // The phase sphere: two half spheres back to back across the plane along the pointer. Its
        // dark half faces the front at new moon; it turns about the pointer by the phase, the
        // silver half coming round from the side towards the Sun, anticlockwise of the Moon.
        let sphere = Self.turned(dials: dials.moonPointer, z: Self.moonSphereMiddle + lift, out: FrontDialLayout.moonSphereRadiusOut)
        let phase = simd_float4x4(simd_quatf(angle: Float(dials.moonPhase * .pi / 180), axis: [0, 1, 0]))
        let silverDown = simd_float4x4(simd_quatf(angle: .pi, axis: [0, 1, 0]))  // the dome on −z: towards the back at phase 0
        items.append(draw(moonPointer, sphere * phase * silverDown, mesh: halfSphere, material: .silver))
        items.append(draw(moonPointer, sphere * phase, mesh: halfSphere, material: .phaseDark))
        return items
    }

    /// A part drawn along +y unturned, moved `out` millimeters along it and to depth `z`, then
    /// turned about the dial's center to `degrees` clockwise from 12 seen from the front.
    static func turned(dials degrees: Double, z: Double, out: Double = 0) -> simd_float4x4 {
        var shift = matrix_identity_float4x4
        shift.columns.3 = SIMD4(0, Float(out), 0, 1)
        return MechanismScene.placed(SIMD3(0, 0, Float(z)), turnedBy: degrees * .pi / 180) * shift
    }
}
