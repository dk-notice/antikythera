import Geometry
import Mechanism
import Renderer
import simd

/// The mechanism as the renderer sees it: every part's mesh uploaded once, and for a given moment
/// each part placed at its angle. Holds no astronomy: the angles come from Mechanism.
///
/// Hypothetical parts (no physical evidence: gears, the Callippic dial's pointer and engraved
/// lines) are drawn in pale bronze, so they can be told from the surviving ones (CLAUDE.md, "Code style for this project"); the window's label says so.
///
/// b1 and every gear behind it that turns about a fixed axis (`BackGearAngles`), each on its axis
/// (`BackLayout`) in its layer's plane; a shaft on every back axis; the back and front plates
/// (shown by default), the front one carrying the zodiac and the calendar ring (`FrontDial`). The Moon's uneven train (`LunarTable`): k1 and k2 go
/// round with the e3/e4 table, so their places are worked out for each moment; the pin on k1 and
/// the short axles k1 and k2 turn on go round with them. The back dials' pointers
/// (`BackDialPointers`) and the front's central pointers (`FrontDial`) are drawn with or without
/// the plates, the front's ring display and what rests on it with `Plate.display`; the engraved
/// scales only with the plates. The gearing on b1's front, its pillars
/// and the Strap (`FrontGearTrains`), turning with b1, are drawn always, as the back gears are.
@MainActor
final class MechanismScene {
    private struct Part {
        let mesh: MeshHandle
        /// Where its unturned frame sits: millimeters, +Z towards the front.
        let offset: SIMD3<Float>
    }

    private let gears: [(label: String, part: Part, isHypothetical: Bool)]
    /// The Moon's uneven train: each gear's mesh and the depth of its middle; its axis is
    /// `LunarTable.center`, which moves for k1 and k2.
    private let moonGears: [(label: String, mesh: MeshHandle, z: Float)]
    /// The pin on k1 and the axles of k1 and k2: each mesh, its axis (by gear: the pin follows
    /// `LunarTable.pin`) and the depth of its middle.
    private let tableParts: [(on: String, mesh: MeshHandle, z: Float)]
    private let shafts: [Part]
    /// Each plate's parts and what they're made of: the back plate carries its engraved scales.
    private let plates: [Plate: [(part: Part, material: Material)]]
    /// The back dials' pointers, each with its dial's name, and where its middle sits front to
    /// back; placed for each moment (`BackDialPointers`).
    private let pointers: BackDialPointers
    /// The front dial: the Dial Plate round it and the calendar ring (with the front plate), the
    /// ring display with what rests on it (with `Plate.display`), and the central pointers (always).
    private let frontDial: FrontDial
    /// The gearing on b1's front, between b1 and the Strap, with the pillars and the Strap.
    private let frontGears: FrontGearTrains
    /// The Circular Plate (shown or hidden with the plates), its sub-plate, the true Sun's
    /// follower and the outer tubes (step 7d).
    private let circularPlate: CircularPlate
    /// a1, the axle and the knob at b1's 3 o'clock (step 8c).
    private let crank: CrankParts

    init(renderer: FrameRenderer) throws {
        gears = try BackGearAngles.gears.map { label in
            guard let spec = GearSpec.back(label) else { preconditionFailure("MechanismScene: no spec for \(label)") }
            let spokes = label == "b1" ? SpokeLayout.b1 : SpokeLayout.back(for: spec)
            let center = BackLayout.center(of: label)
            return (label, Part(mesh: try renderer.upload(GearShape.mesh(for: spec, spokes: spokes)),
                                offset: SIMD3(Float(center.x), Float(center.y), Float(BackLayout.middle(of: label)))),
                    spec.isHypothetical)
        }
        func depth(_ gear: String) -> Double {
            LunarTable.layers[gear].map { BackLayout.layerMiddles[$0] } ?? BackLayout.middle(of: gear)
        }
        moonGears = try LunarTable.gears.map { label in
            guard let spec = GearSpec.back(label) else { preconditionFailure("MechanismScene: no spec for \(label)") }
            let shape = label == "k2"
                ? GearShape.mesh(for: spec, slot: LunarTable.slot, width: LunarTable.slotWidth)
                : GearShape.mesh(for: spec, spokes: SpokeLayout.back(for: spec))
            return (label, try renderer.upload(shape), Float(depth(label)))
        }
        // The pin runs from k1's middle back through k2, 0.8 mm past k2's back face, so it shows
        // from the back. k1's axle runs forward from k1's middle to e3's, the table it is mounted
        // on; k2's runs back from its middle as far as the pin, where a bracket (not drawn) would
        // hold it.
        let k2Back = depth("k2") - GearSpec.back("k2")!.thickness / 2 - 0.8  // chosen (step 4b)
        let axleRadius = 0.5  // chosen: not published (step 4b)
        tableParts = try [("pin", depth("k1"), k2Back, LunarTable.pinRadius),
                          ("k1", BackLayout.middle(of: "e3"), depth("k1"), axleRadius),
                          ("k2", depth("k2"), k2Back, axleRadius)].map { on, front, back, radius in
            (on, try renderer.upload(ShaftShape.mesh(radius: radius, length: front - back)), Float((front + back) / 2))
        }
        shafts = try BackLayout.axes.map { axis in
            let span = BackLayout.shaft(of: axis)
            return Part(mesh: try renderer.upload(ShaftShape.mesh(radius: BackLayout.shaftRadius,
                                                                  length: span.upperBound - span.lowerBound)),
                        offset: SIMD3(Float(axis.position.x), Float(axis.position.y),
                                      Float((span.lowerBound + span.upperBound) / 2)))
        }
        let backZ = Float(BackLayout.layerMiddles[BackLayout.plateLayer])
        let backPlate = Part(mesh: try renderer.upload(BackPlateShape.mesh()), offset: SIMD3(0, 0, backZ))
        func scales(hypothetical: Bool) throws -> Part {
            Part(mesh: try renderer.upload(BackScalesShape.mesh(width: BackDialPointers.engravingWidth,
                                                                depth: BackDialPointers.engravingDepth,
                                                                hypothetical: hypothetical)),
                 offset: SIMD3(0, 0, Float(BackDialPointers.engravingMiddle)))
        }
        pointers = try BackDialPointers(renderer: renderer)
        let frontZ = Float(FrontLayout.plateMiddle)
        let parapegmaPlates = try [FrontLayout.upperParapegmaPlate, FrontLayout.lowerParapegmaPlate].map { rect in
            (Part(mesh: try renderer.upload(PlateShape.mesh(minX: rect.minX, maxX: rect.maxX, minY: rect.minY,
                                                            maxY: rect.maxY, thickness: FrontLayout.plateThickness)),
                  offset: SIMD3(0, 0, frontZ)), Material.bronze)
        }
        frontDial = try FrontDial(renderer: renderer)
        frontGears = try FrontGearTrains(renderer: renderer)
        circularPlate = try CircularPlate(renderer: renderer)
        crank = try CrankParts(renderer: renderer)
        // The eclipse glyphs, engraved in their Saros cells like the scales (`BackDialLayout.glyphMark`).
        let glyphMarks = Part(mesh: try renderer.upload(LetteringShape.mesh(EclipseGlyphs.all.flatMap(BackDialLayout.glyphMark),
                                                                            depth: BackDialPointers.engravingDepth)),
                              offset: SIMD3(0, 0, Float(BackDialPointers.engravingMiddle)))
        plates = [.back: [(backPlate, .bronze), (try scales(hypothetical: false), .engraving),
                          (try scales(hypothetical: true), .paleBronze), (glyphMarks, .engraving)],
                  .front: parapegmaPlates]
    }

    func scene(at moment: Moment, camera: Camera, plates shown: Set<Plate> = Plate.shownByDefault,
               options: ReconstructionOptions = .standard) -> RenderScene {
        var items = gears.map { gear in
            DrawItem(mesh: gear.part.mesh,
                     transform: Self.placed(gear.part.offset, turnedBy: BackGearAngles.angle(of: gear.label, at: moment)),
                     material: gear.isHypothetical ? .paleBronze : .bronze)
        }
        for gear in moonGears {
            let center = LunarTable.center(of: gear.label, at: moment)
            items.append(DrawItem(mesh: gear.mesh,
                                  transform: Self.placed(SIMD3(Float(center.x), Float(center.y), gear.z),
                                                         turnedBy: BackGearAngles.angle(of: gear.label, at: moment, options: options)),
                                  material: .bronze))
        }
        for part in tableParts {
            let center = part.on == "pin" ? LunarTable.pin(at: moment, options: options) : LunarTable.center(of: part.on, at: moment)
            items.append(DrawItem(mesh: part.mesh, transform: Self.placed(SIMD3(Float(center.x), Float(center.y), part.z), turnedBy: 0),
                                  material: .bronze))
        }
        items += shafts.map { DrawItem(mesh: $0.mesh, transform: Self.placed($0.offset, turnedBy: 0), material: .bronze) }
        items += pointers.items(at: moment, options: options)
        items += frontDial.items(at: moment, options: options)
        items += frontGears.items(at: moment, options: options)
        items += circularPlate.items(at: moment, showsPlate: shown.contains(.circular), options: options)
        items += crank.items(at: moment)
        if shown.contains(.front) { items += frontDial.plateItems(at: moment, options: options) }
        if shown.contains(.display) { items += frontDial.displayItems(at: moment, options: options) }
        for plate in Plate.allCases where shown.contains(plate) {
            items += plates[plate, default: []].map {
                DrawItem(mesh: $0.part.mesh, transform: Self.placed($0.part.offset, turnedBy: 0), material: $0.material)
            }
        }
        return RenderScene(camera: camera, items: items)
    }

    /// A part turned about its own +Z axis by `angle`, clockwise seen from the front, then moved to
    /// `offset`. The meshes' x, y plane is seen from +Z, where counterclockwise is the positive
    /// turn, so the sign flips.
    static func placed(_ offset: SIMD3<Float>, turnedBy angle: Double) -> simd_float4x4 {
        var transform = simd_float4x4(simd_quatf(angle: Float(-angle), axis: [0, 0, 1]))
        transform.columns.3 = SIMD4(offset, 1)
        return transform
    }
}
