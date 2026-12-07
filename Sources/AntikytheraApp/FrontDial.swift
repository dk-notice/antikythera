import Geometry
import Mechanism
import Renderer
import simd

/// The front dial in 3D, placed for a moment: the Dial Plate round the dial with the zodiac
/// engraved on it and the sink's drilled floor, the calendar ring turned in its sink with its peg
/// in a hole, and the 2021 ring display's discs, so hiding the front plate shows the gearing
/// (`plateItems`); and the pointers and spheres (`items`).
/// Where each turns to comes from Mechanism (`FrontDials`); this only draws them.
///
/// Depths, back to front, all chosen (step 6b) but the sink's: the Dial Plate, its front face
/// flush with the calendar ring's and the Date ring's. The display's rings step forward from the
/// outside in, each a disc's thickness in front of the last: the Date's deepest, then (step 7)
/// Saturn's, Jupiter's and Mars's, then the true Sun's, then (step 7) Venus's and Mercury's. The
/// Date ring is drawn as a whole disc, so it fills the display behind the others; the Sun's as its
/// ring only, since the inner rings would cover the rest of a disc. Above them, a gap apart:
/// the Date pointer, the Sun's pointer with its golden sphere on it, then the Moon pointer, high
/// enough to pass over the golden sphere, carrying the phase sphere. With the 354 ring, the
/// lunar-day pointer goes just above the Date pointer, and everything above it is lifted by its
/// thickness and a gap (`lunarLift`), so the default stack is unchanged.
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
    /// The Date disc's central hole, round the output tubes (8.8 mm [F2021-SI p.19] and 0.2 mm).
    static let dateDiscHole = FrontLayout.circularPlateHole
    /// The output tubes' outside: 8.8 mm from the axis [F2021-SI p.19].
    static let tubeRadius = 8.8  // [F2021-SI p.19]
    /// The central Moon arbor, out through the tubes to the Moon pointer.
    static let moonArborRadius = 1.5      // chosen (step 6b)

    static let displayFront = plateFront + Double(displayOrder.count - 1) * discThickness
    static var dateMiddle: Double { displayFront + gap + FrontDialLayout.datePointer.thickness / 2 }
    static var sunMiddle: Double {
        dateMiddle + FrontDialLayout.datePointer.thickness / 2 + gap + FrontDialLayout.sunPointer.thickness / 2
    }
    static var sunSphereMiddle: Double { sunMiddle + FrontDialLayout.sunPointer.thickness / 2 + FrontDialLayout.sunSphereDiameter / 2 }
    static var moonMiddle: Double {
        sunSphereMiddle + FrontDialLayout.sunSphereDiameter / 2 + gap + FrontDialLayout.moonPointer.thickness / 2
    }
    static var moonSphereMiddle: Double { moonMiddle + FrontDialLayout.moonPointer.thickness / 2 + FrontDialLayout.moonSphereDiameter / 2 }
    static var lunarDayMiddle: Double {
        dateMiddle + FrontDialLayout.datePointer.thickness / 2 + gap + FrontDialLayout.lunarDayPointer.thickness / 2
    }
    /// How far the Sun's and Moon's parts are lifted when the lunar-day pointer is drawn.
    static let lunarLift = FrontDialLayout.lunarDayPointer.thickness + gap

    private struct Part {
        let mesh: MeshHandle
        let z: Double
        let material: Material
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
    /// The display's discs, the Date's and the Sun's, each turning with its pointer.
    private let dateDisc: Part, sunDisc: Part
    /// The pointers, each with a riser joining it to its disc for the Date (`riserOut`), the
    /// golden sphere, the Moon pointer, the phase sphere's two halves, and the central arbor.
    private let datePointer: Part, dateRiser: Part, sunPointer: Part
    private let sunSphere: Part
    private let moonPointer: Part, arbor: Part
    /// The lunar-day pointer, with the 354 ring only, and the arbor reaching up to it when the
    /// stack is lifted.
    private let lunarDayPointer: Part
    /// The nested output tubes, drawn as one, from b1 to the Date disc.
    private let tubes: Part
    private let halfSphere: MeshHandle

    init(renderer: FrameRenderer) throws {
        let t = FrontLayout.plateThickness, sink = FrontDialLayout.ringThickness
        let rect = FrontLayout.dialPlate
        let engraving = BackDialPointers.engravingWidth, depth = BackDialPointers.engravingDepth
        plate = [
            Part(mesh: try renderer.upload(PlateShape.mesh(minX: rect.minX, maxX: rect.maxX, minY: rect.minY, maxY: rect.maxY,
                                                           thickness: t, holeRadius: FrontLayout.dialRadius)),
                 z: FrontLayout.plateMiddle, material: .bronze),
            Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontLayout.dialPlateHole, outer: FrontLayout.calendarInner, thickness: t)),
                 z: FrontLayout.plateMiddle, material: .bronze),
            Part(mesh: try renderer.upload(FrontScalesShape.zodiac(width: engraving, depth: depth)),
                 z: Self.engravingMiddle, material: .engraving),
        ]
        var floors: [ReconstructionOptions.CalendarRingKind: Part] = [:]
        var engravings: [ReconstructionOptions.CalendarRingKind: Part] = [:]
        for kind in [ReconstructionOptions.CalendarRingKind.egyptian365, .lunar354] {
            floors[kind] = Part(mesh: try renderer.upload(RingShape.drilled(inner: FrontLayout.calendarInner, outer: FrontLayout.dialRadius,
                                                                            thickness: t - sink, holeCircle: FrontLayout.holeCircleRadius,
                                                                            holeDegrees: FrontDialLayout.holeDegrees(kind),
                                                                            holeDiameter: FrontDialLayout.holeDiameter)),
                                z: Self.plateBack + (t - sink) / 2, material: .bronze)
            engravings[kind] = Part(mesh: try renderer.upload(FrontScalesShape.calendar(kind, width: engraving, depth: depth)),
                                    z: Self.engravingMiddle, material: .engraving)
        }
        sinkFloor = floors
        ringEngraving = engravings
        let c = FrontDialLayout.ringClearance
        ring = Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontLayout.calendarInner + c, outer: FrontLayout.dialRadius - c,
                                                             thickness: sink)),
                    z: Self.plateFront - sink / 2, material: .bronze)
        peg = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontDialLayout.pegDiameter / 2, length: t - sink)),
                   z: Self.plateBack + (t - sink) / 2, material: .bronze)

        let date = FrontLayout.ring("date"), sun = FrontLayout.ring("sun")
        let edge = FrontDialLayout.displayClearance
        dateDisc = Part(mesh: try renderer.upload(RingShape.mesh(inner: Self.dateDiscHole, outer: date.outerRadius - edge,
                                                                  thickness: Self.discThickness)),
                        z: Self.discMiddle("date"), material: .bronze)
        datePointer = Part(mesh: try renderer.upload(PointerShape.frontMesh(FrontDialLayout.datePointer)), z: Self.dateMiddle,
                           material: .darkBronze)
        // The Date pointer stands above the whole stack of discs, to clear the planets' (step 7):
        // a post under its inner end holds it on the Date disc.
        let riserFrom = Self.discMiddle("date") + Self.discThickness / 2
        let riserTo = Self.dateMiddle - FrontDialLayout.datePointer.thickness / 2
        dateRiser = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontDialLayout.datePointer.width / 2, length: riserTo - riserFrom)),
                         z: (riserFrom + riserTo) / 2, material: .darkBronze)
        sunDisc = Part(mesh: try renderer.upload(RingShape.mesh(inner: sun.innerRadius, outer: sun.outerRadius, thickness: Self.discThickness)),
                       z: Self.discMiddle("sun"), material: .paleBronze)
        sunPointer = Part(mesh: try renderer.upload(PointerShape.frontMesh(FrontDialLayout.sunPointer)), z: Self.sunMiddle,
                          material: .paleBronze)
        sunSphere = Part(mesh: try renderer.upload(SphereShape.mesh(radius: FrontDialLayout.sunSphereDiameter / 2)),
                         z: Self.sunSphereMiddle, material: .gold)
        moonPointer = Part(mesh: try renderer.upload(PointerShape.frontMesh(FrontDialLayout.moonPointer, hubRadius: FrontDialLayout.moonHubRadius)),
                           z: Self.moonMiddle, material: .darkBronze)
        lunarDayPointer = Part(mesh: try renderer.upload(PointerShape.frontMesh(FrontDialLayout.lunarDayPointer,
                                                                                hubRadius: FrontDialLayout.lunarDayHubRadius)),
                               z: Self.lunarDayMiddle, material: .paleBronze)
        let arborFrom = Self.discMiddle("date"), arborTo = Self.moonMiddle
        arbor = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: Self.moonArborRadius, length: arborTo - arborFrom)),
                     z: (arborFrom + arborTo) / 2, material: .bronze)
        let tubesFrom = GearSpec.b1.thickness / 2, tubesTo = Self.discMiddle("date") + Self.discThickness / 2
        tubes = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: Self.tubeRadius, length: tubesTo - tubesFrom)),
                     z: (tubesFrom + tubesTo) / 2, material: .bronze)
        halfSphere = try renderer.upload(SphereShape.hemisphere(radius: FrontDialLayout.moonSphereDiameter / 2))
    }

    /// The plate round the dial, the zodiac, the calendar ring and the display's discs: drawn with
    /// the front plate, so hiding it shows the gearing.
    func plateItems(at moment: Moment, options: ReconstructionOptions) -> [DrawItem] {
        let dials = FrontDials(at: moment, options: options)
        let kind = options.calendarRing
        var items = (plate + [sinkFloor[kind]!]).map { DrawItem(mesh: $0.mesh, transform: Self.turned(dials: 0, z: $0.z), material: $0.material) }
        items += [ring, ringEngraving[kind]!].map {
            DrawItem(mesh: $0.mesh, transform: Self.turned(dials: dials.calendarRing, z: $0.z), material: $0.material)
        }
        let pegAt = FrontDialLayout.pegOnRing
        items.append(DrawItem(mesh: peg.mesh, transform: Self.turned(dials: dials.calendarRing, z: peg.z, out: pegAt.y), material: peg.material))
        items.append(DrawItem(mesh: dateDisc.mesh, transform: Self.turned(dials: dials.datePointer, z: dateDisc.z), material: dateDisc.material))
        items.append(DrawItem(mesh: sunDisc.mesh, transform: Self.turned(dials: dials.sunPointer, z: sunDisc.z), material: sunDisc.material))
        return items
    }

    /// The pointers and spheres: drawn with or without the plate, as the back pointers are.
    func items(at moment: Moment, options: ReconstructionOptions) -> [DrawItem] {
        let dials = FrontDials(at: moment, options: options)
        let lift = dials.lunarDayPointer == nil ? 0 : Self.lunarLift
        // The Date pointer's riser stands 0.5 mm in from the pointer's inner end (chosen: not published).
        var items = [
            DrawItem(mesh: datePointer.mesh, transform: Self.turned(dials: dials.datePointer, z: datePointer.z), material: datePointer.material),
            DrawItem(mesh: dateRiser.mesh, transform: Self.turned(dials: dials.datePointer, z: dateRiser.z, out: FrontDialLayout.datePointer.from + 0.5),
                     material: dateRiser.material),
            DrawItem(mesh: sunPointer.mesh, transform: Self.turned(dials: dials.sunPointer, z: sunPointer.z + lift), material: sunPointer.material),
        ]
        if let lunarDay = dials.lunarDayPointer {
            items.append(DrawItem(mesh: lunarDayPointer.mesh, transform: Self.turned(dials: lunarDay, z: lunarDayPointer.z),
                                  material: lunarDayPointer.material))
        }
        items.append(DrawItem(mesh: sunSphere.mesh, transform: Self.turned(dials: dials.sunPointer, z: sunSphere.z + lift,
                                                                          out: FrontDialLayout.sunSphereRadiusOut),
                              material: sunSphere.material))
        items.append(DrawItem(mesh: moonPointer.mesh, transform: Self.turned(dials: dials.moonPointer, z: moonPointer.z + lift), material: moonPointer.material))
        // The central arbor reaches the Moon pointer, so it rises with the lift: stretched along z.
        var arborPlace = Self.turned(dials: 0, z: arbor.z + lift / 2)
        arborPlace.columns.2 *= Float((Self.moonMiddle + lift - Self.discMiddle("date")) / (Self.moonMiddle - Self.discMiddle("date")))
        items.append(DrawItem(mesh: arbor.mesh, transform: arborPlace, material: arbor.material))
        items.append(DrawItem(mesh: tubes.mesh, transform: Self.turned(dials: 0, z: tubes.z), material: tubes.material))
        // The phase sphere: two half spheres back to back across the plane along the pointer. Its
        // dark half faces the front at new moon; it turns about the pointer by the phase, the
        // silver half coming round from the side towards the Sun, anticlockwise of the Moon.
        let sphere = Self.turned(dials: dials.moonPointer, z: Self.moonSphereMiddle + lift, out: FrontDialLayout.moonSphereRadiusOut)
        let phase = simd_float4x4(simd_quatf(angle: Float(dials.moonPhase * .pi / 180), axis: [0, 1, 0]))
        let silverDown = simd_float4x4(simd_quatf(angle: .pi, axis: [0, 1, 0]))  // the dome on −z: towards the back at phase 0
        items.append(DrawItem(mesh: halfSphere, transform: sphere * phase * silverDown, material: .silver))
        items.append(DrawItem(mesh: halfSphere, transform: sphere * phase, material: .phaseDark))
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
