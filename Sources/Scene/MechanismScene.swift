#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif
import Geometry
import Mechanism

/// The mechanism as a renderer draws it: every part's mesh built once, and for a given moment
/// each part placed at its angle. Holds no astronomy: the angles come from Mechanism.
///
/// Hypothetical parts (no physical evidence: gears, the Callippic dial's pointer and engraved
/// lines) are drawn in pale bronze, so they can be told from the surviving ones (CLAUDE.md, "Code style for this project"); the window's label says so.
/// Every part carries its class from `Evidence`, so the evidence view (`EvidenceView`) can tint
/// it or leave it out.
///
/// b1 and every gear behind it that turns about a fixed axis (`BackGearAngles`), each on its axis
/// (`BackLayout`) in its layer's plane; a shaft on every back axis; the Main Plate with what it
/// holds (step 22), the back and front plates (shown by default), the front one carrying the zodiac and the calendar ring (`FrontDial`). The Moon's uneven train (`LunarTable`): k1 and k2 go
/// round with the e3/e4 table, so their places are worked out for each moment; the pin on k1 and
/// the stepped stud k1 and k2 turn on go round with them. The back dials' pointers
/// (`BackDialPointers`) and the front's central pointers (`FrontDial`) are drawn with or without
/// the plates, the front's ring display and what rests on it with `Plate.display`, the Earth's
/// dome with `Plate.earthDome` and the Moon phase cylinder with `Plate.moonCylinder`; the engraved
/// scales only with the plates. The gearing on b1's front, its pillars
/// and the Strap (`FrontGearTrains`), turning with b1, are drawn always, as the back gears are.
@MainActor
public final class MechanismScene {
    private struct Part {
        let mesh: MeshHandle
        /// Where its unturned frame sits: millimeters, +Z towards the front.
        let offset: SIMD3<Float>
    }

    private let gears: [(label: String, part: Part, isLost: Bool)]
    /// The Moon's uneven train: each gear's mesh and the depth of its middle; its axis is
    /// `LunarTable.center`, which moves for k1 and k2.
    private let moonGears: [(label: String, mesh: MeshHandle, z: Float)]
    /// The pin on k1 and the axles of k1 and k2: each mesh, its axis (by gear: the pin follows
    /// `LunarTable.pin`) and the depth of its middle.
    private let tableParts: [(name: String, on: String, mesh: MeshHandle, z: Float)]
    /// The lost piece that closed k2's slot at the rim, with its tooth (`LunarTable.closingPiece`).
    private let slotPiece: MeshHandle
    /// Each back shaft, pale when it carries only hypothetical gears (p's, the Callippic dial's:
    /// step 45).
    private let shafts: [(name: String, part: Part, material: Material)]
    /// k2's bridge and the lug it stands on, on e4's rim: each mesh and the depth of its middle (step 33).
    private let k2Bridge: Part, k2BridgeLug: Part
    /// The block beside k1 and its peg (step 47), drawn about e like the bridge.
    private let tableBlock: Part, tableBlockPeg: Part
    /// Each plate's parts, what they're made of and their names (`Connections`): the back plate
    /// carries its engraved scales, the Main Plate its spacers.
    private let plates: [Plate: [(part: Part, material: Material, name: String)]]
    /// Each Back Cover catch's button and bolt, drawn with the Back Cover, with how far the bolt
    /// slides back to leave its slot in the wall (the exploded view draws it back, step 44).
    private let backCoverBolts: [(part: Part, name: String, back: SIMD3<Float>)]
    /// The four long inscriptions, each with its plate, in each language (steps 27i, 27j): its
    /// letters on the bronze, and the ones the editors restored, drawn only in the Bronze and By
    /// Evidence looks (`EvidenceView.restoresLetters`, steps 27e, 55), where they stand in the places the lost letters had.
    /// Each is built the first time it is drawn (`inscription(on:in:)`), not with the scene: the
    /// English and the covers' are seldom shown, and building every inscription in both
    /// languages took most of the scene's 2 s (light session, 2026-12-13).
    private let inscriptions: [Plate: (name: String, build: @MainActor (LetteringLanguage) throws -> (plain: Part, restored: Part))]
    /// The inscriptions built so far, by plate and language.
    private var builtInscriptions: [Plate: [LetteringLanguage: (plain: Part, restored: Part)]] = [:]
    /// The back dials' words, the eclipse glyphs' and the rest, in each language (step 27h):
    /// drawn with the back plate, in the language shown; each language built the first time it is
    /// drawn, as the inscriptions are.
    private let buildBackDialWords: @MainActor (LetteringLanguage) throws -> [(part: Part, material: Material, name: String)]
    /// The back dials' words built so far, by language.
    private var builtBackDialWords: [LetteringLanguage: [(part: Part, material: Material, name: String)]] = [:]
    /// The lettering that couldn't be built, logged once each and not tried again.
    private var failedLettering: Set<String> = []
    /// b1's brackets on the Main Plate: each one's mesh, built at 12 o'clock, and its turn from there (step 22).
    private let brackets: [(mesh: MeshHandle, angle: Double)]
    /// The back dials' pointers, each with its dial's name, and where its middle sits front to
    /// back; placed for each moment (`BackDialPointers`).
    private let pointers: BackDialPointers
    /// The front dial: the Dial Plate round it and the calendar ring (with the front plate), the
    /// ring display with what rests on it (with `Plate.display`), the Earth's dome (with
    /// `Plate.earthDome`, on the Moon phase cylinder), the cylinder with its spacer (with
    /// `Plate.moonCylinder`), and the central pointers (always).
    private let frontDial: FrontDial
    /// The gearing on b1's front, between b1 and the Strap, with the pillars and the Strap.
    private let frontGears: FrontGearTrains
    /// The Circular Plate (shown or hidden with the plates), its sub-plate, the true Sun's
    /// follower and the outer tubes (step 7d).
    private let circularPlate: CircularPlate
    /// a1, the axle and the knob at b1's 3 o'clock (step 8c).
    private let crank: CrankParts
    /// Every gear's label, built the first time labels are shown (step 20b).
    let labels: GearLabels
    /// The plates' and brackets' labels, built with the gears' (step 20c).
    private(set) var partLabels: PartLabels!
    /// Every mesh the scene draws, built here with no GPU; a renderer copies the list to its
    /// GPU (step 72). The exploded view measures depths from the meshes' boxes.
    public let meshes: MeshList

    public init() throws {
        // A local the builders below capture, as `self` can't be until every part is built.
        let meshes = MeshList()
        self.meshes = meshes
        var gearFaces: [GearLabels.Face] = []
        gears = try BackGearAngles.gears.map { label in
            guard let spec = GearSpec.back(label) else { preconditionFailure("MechanismScene: no spec for \(label)") }
            let spokes = label == "b1" ? SpokeLayout.b1 : SpokeLayout.ring(for: spec)
            let center = BackLayout.center(of: label)
            // b1 and b2 turn on the fixed tube and have a hole for it (step 32).
            let bore = FrontGearLayout.centralBore(of: label)
            let mesh = try meshes.add(GearShape.mesh(for: spec, spokes: spokes, bore: bore))
            var face = GearLabels.Face(mesh: mesh, spec: spec, outline: GearShape.outline(for: spec, spokes: spokes, bore: bore),
                                       clearOf: bore ?? BackLayout.shaftRadius(of: BackLayout.axisName(of: label)))
            // b1's back slides on the spacers under its rim (`Frame.spacers`, step 22): a face
            // pressed against something gets no label.
            if label == "b1" { face.faces = [false] }
            // e4 lies on e3's back face, one piece with it (step 33): its front carries no label.
            if label == "e4" { face.faces = [true] }
            gearFaces.append(face)
            return (label, Part(mesh: mesh, offset: SIMD3(Float(center.x), Float(center.y), Float(BackLayout.middle(of: label)))),
                    spec.isLost)
        }
        func depth(_ gear: String) -> Double { BackLayout.middle(of: gear) }
        moonGears = try LunarTable.gears.map { label in
            guard let spec = GearSpec.back(label) else { preconditionFailure("MechanismScene: no spec for \(label)") }
            // k2's slot runs out through its rim (step 46): the piece that closed it is drawn
            // apart (`slotPiece`).
            let outline = label == "k2"
                ? GearShape.outline(for: spec, openSlotFrom: LunarTable.slot.lowerBound, width: LunarTable.slotWidth)
                : GearShape.outline(for: spec, spokes: SpokeLayout.ring(for: spec), bore: nil)
            let mesh = try meshes.add(Extrusion.mesh(of: outline, thickness: spec.thickness))
            // b3 is on the central arbor, wider than the other shafts; k1 and k2 on their stud.
            let shaft = label == "k1" ? LunarTable.studBaseRadius : label == "k2" ? LunarTable.studStepRadius
                : BackLayout.shaftRadius(of: BackLayout.axisName(of: label))
            // k2's label keeps off the whole slot, out to the tip: the closing piece is no part of it.
            let keepOff = label == "k2"
                ? GearShape.outline(for: spec, slot: LunarTable.slot.lowerBound...spec.tipRadius, width: LunarTable.slotWidth)
                : outline
            gearFaces.append(GearLabels.Face(mesh: mesh, spec: spec, outline: keepOff, clearOf: shaft))
            return (label, mesh, Float(depth(label)))
        }
        let k2 = GearSpec.back("k2")!
        slotPiece = try meshes.add(Extrusion.mesh(of: GearShape.closingPiece(for: k2, from: LunarTable.slot.upperBound,
                                                                                  width: LunarTable.slotWidth),
                                                       thickness: k2.thickness))
        // The pin runs from k1's middle back through k2's slot to k2's back face, so the bridge
        // can pass behind (step 8e). The stud's base stands on e3 and carries k1; its step, on
        // k2's axis, carries k2 and ends in the bridge (`LunarTable.stud`, step 46).
        let base = LunarTable.studBaseSpan, step = LunarTable.studStepSpan
        tableParts = try [("k1 pin", "k1 pin", depth("k1"), LunarTable.k2BackFace, LunarTable.pinRadius),
                          (LunarTable.stud, "k1", base.upperBound, base.lowerBound, LunarTable.studBaseRadius),
                          (LunarTable.stud, "k2", step.upperBound, step.lowerBound, LunarTable.studStepRadius)].map { name, on, front, back, radius in
            (name, on, try meshes.add(ShaftShape.mesh(radius: radius, length: front - back)), Float((front + back) / 2))
        }
        // What holds k2 (step 33): its bridge, a strip from past the stud out to its lug, which
        // stands on e4's rim, one piece with e3 [FJ2012 §2.4.3]. Drawn along +y from e, turned
        // with the table.
        let bridge = LunarTable.bridgeSpan, lug = LunarTable.lugSpan, w = LunarTable.bridgeWidth
        k2Bridge = Part(mesh: try meshes.add(PlateShape.mesh(minX: -w / 2, maxX: w / 2, minY: LunarTable.k2Distance - w / 2,
                                                                  maxY: LunarTable.lugDistance + LunarTable.lugLength / 2,
                                                                  thickness: bridge.upperBound - bridge.lowerBound)),
                        offset: SIMD3(0, 0, Float((bridge.lowerBound + bridge.upperBound) / 2)))
        // The lug stops at the bridge's front face, so the two closed pieces touch, not overlap.
        k2BridgeLug = Part(mesh: try meshes.add(PlateShape.mesh(minX: -LunarTable.lugWidth / 2, maxX: LunarTable.lugWidth / 2,
                                                                     minY: LunarTable.lugDistance - LunarTable.lugLength / 2,
                                                                     maxY: LunarTable.lugDistance + LunarTable.lugLength / 2,
                                                                     thickness: lug.upperBound - bridge.upperBound)),
                           offset: SIMD3(0, 0, Float((bridge.upperBound + lug.upperBound) / 2)))
        // The block beside k1 and the peg through it (step 47), about e with k1 along +y, so they
        // turn with the table as the bridge does.
        func onTable(_ loop: [SIMD2<Double>]) -> [SIMD2<Double>] {
            func clockwise(_ p: SIMD2<Double>, _ degrees: Double) -> SIMD2<Double> {
                let a = degrees * .pi / 180
                return SIMD2(p.x * cos(a) + p.y * sin(a), -p.x * sin(a) + p.y * cos(a))
            }
            return loop.map { clockwise(clockwise($0, LunarTable.blockTurn) + SIMD2(0, LunarTable.blockDistance), LunarTable.blockDegrees) }
        }
        let peg = onTable(Outline.rectangle(minX: -LunarTable.pegAcross / 2, maxX: LunarTable.pegAcross / 2,
                                            minY: -LunarTable.pegAlong / 2, maxY: LunarTable.pegAlong / 2))
        let blockOutline = Outline(outer: onTable(Outline.rectangle(minX: -LunarTable.blockWidth / 2, maxX: LunarTable.blockWidth / 2,
                                                                    minY: -LunarTable.blockLength / 2, maxY: LunarTable.blockLength / 2)),
                                   holes: [peg.reversed()])
        let block = LunarTable.blockSpan, pegSpan = LunarTable.pegSpan
        tableBlock = Part(mesh: try meshes.add(Extrusion.mesh(of: blockOutline, thickness: block.upperBound - block.lowerBound)),
                          offset: SIMD3(0, 0, Float((block.lowerBound + block.upperBound) / 2)))
        tableBlockPeg = Part(mesh: try meshes.add(Extrusion.mesh(of: Outline(outer: peg), thickness: pegSpan.upperBound - pegSpan.lowerBound)),
                             offset: SIMD3(0, 0, Float((pegSpan.lowerBound + pegSpan.upperBound) / 2)))
        // Axis b's shaft is the central arbor, which runs on to the Moon phase cylinder: `FrontDial`
        // draws it whole (step 32).
        shafts = try BackLayout.backShaftAxes.map { axis in
            let span = BackLayout.shaft(of: axis)
            let name = Connections.shaft(axis.name)
            return (name,
                    Part(mesh: try meshes.add(ShaftShape.mesh(radius: BackLayout.shaftRadius(of: axis.name),
                                                                   length: span.upperBound - span.lowerBound)),
                         offset: SIMD3(Float(axis.position.x), Float(axis.position.y),
                                       Float((span.lowerBound + span.upperBound) / 2))),
                    Connections.evidence(of: name) == .hypothetical ? Material.paleBronze : .bronze)
        }
        let backZ = Float(BackLayout.backPlateMiddle)
        let backPlate = Part(mesh: try meshes.add(BackPlateShape.mesh()), offset: SIMD3(0, 0, backZ))
        func scale(_ dial: String) throws -> Part {
            Part(mesh: try meshes.add(BackScalesShape.mesh(of: dial, width: BackDialLayout.engravingWidth,
                                                                depth: BackDialPointers.engravingDepth)),
                 offset: SIMD3(0, 0, Float(BackDialPointers.engravingMiddle)))
        }
        pointers = try BackDialPointers(meshes: meshes)
        let frontZ = Float(FrontLayout.plateMiddle)
        let parapegmaPlates = try [FrontLayout.upperParapegmaPlate, FrontLayout.lowerParapegmaPlate].map { rect in
            (Part(mesh: try meshes.add(PlateShape.mesh(minX: rect.minX, maxX: rect.maxX, minY: rect.minY,
                                                            maxY: rect.maxY, thickness: FrontLayout.plateThickness)),
                  offset: SIMD3(0, 0, frontZ)), Material.bronze, "Parapegma Plate")
        }
        // The Parapegma Inscription on the Parapegma Plates' fronts (step 26a), standing proud of
        // them as the zodiac's engraving does of the Dial Plate.
        func lettering(_ letters: [Lettering], z: Double) throws -> Part {
            Part(mesh: try meshes.add(LetteringShape.mesh(letters, depth: BackDialPointers.engravingDepth)), offset: SIMD3(0, 0, Float(z)))
        }
        // The English translations' lines carry their restored letters as `lost`: drawn one kind at a time.
        func lettering(_ lines: [Lettering], z: Double, drawing letters: LetteringShape.Letters) throws -> Part {
            Part(mesh: try meshes.add(LetteringShape.mesh(lines, depth: BackDialPointers.engravingDepth, drawing: letters)),
                 offset: SIMD3(0, 0, Float(z)))
        }
        frontDial = try FrontDial(meshes: meshes)
        frontGears = try FrontGearTrains(meshes: meshes)
        circularPlate = try CircularPlate(meshes: meshes)
        crank = try CrankParts(meshes: meshes)
        // The dials' letters, the surviving or the lost ones (`MarkingEvidence`, step 27f), engraved
        // like the scales: the two parts together are the whole.
        func dialLettering(_ lines: [Lettering], _ letters: LetteringShape.Letters) throws -> Part {
            Part(mesh: try meshes.add(LetteringShape.mesh(lines, depth: BackDialPointers.engravingDepth, drawing: letters)),
                 offset: SIMD3(0, 0, Float(BackDialPointers.engravingMiddle)))
        }
        // The eclipse glyphs in their Saros cells (`BackDialLayout.glyphMark`), and the other back
        // inscriptions (step 25a): months, years, skipped days, the small dials' words; in each
        // language (step 27h).
        buildBackDialWords = { language in
            let glyphs = EclipseGlyphs.all.flatMap { BackDialLayout.glyphMark($0, language) }
            let inscriptions = BackDialLayout.dialInscriptions(language)
            return [(try dialLettering(glyphs, .surviving), .engraving, "eclipse glyphs"),
                    (try dialLettering(glyphs, .lost), .engraving, "eclipse glyphs, reconstructed"),
                    (try dialLettering(inscriptions, .surviving), .engraving, "back dial inscriptions"),
                    (try dialLettering(inscriptions, .lost), .engraving, "back dial inscriptions, reconstructed")]
        }
        // The long inscriptions, each in Greek (its read letters, and its restored ones for the
        // Bronze and By Evidence looks, steps 27e, 55) and in English, the editions' translations (steps 27i, 27j), whose lines
        // carry their restored letters as `lost`.
        func inscription(_ name: String, z: Double, greek: @escaping ((InscriptionLetter) -> Bool) -> [Lettering],
                         english: @escaping ((String, Double) -> ClosedRange<Double>) -> [Lettering])
            -> (name: String, build: @MainActor (LetteringLanguage) throws -> (plain: Part, restored: Part)) {
            (name, { language in
                switch language {
                case .greek:
                    return (try lettering(greek(\.survives), z: z), try lettering(greek(\.isRestored), z: z))
                case .english:
                    let lines = english { LetteringShape.inkExtent(of: $0, height: $1) }
                    return (try lettering(lines, z: z, drawing: .surviving), try lettering(lines, z: z, drawing: .lost))
                }
            })
        }
        // The Back Cover Inscription on the cover's inside face, read from the front (step 25c),
        // standing off the face towards the back plate as the back plate's letters stand off its
        // back face. The Front Cover Inscription on the cover's outside face, read from the front
        // (step 26b), set 0.01 mm into the face and standing 0.05 mm proud of it, as the Back
        // Cover's letters stand off its inside face. The Parapegma Inscription on the Parapegma
        // Plates' fronts (step 26a), standing proud of them as the zodiac's engraving does of the
        // Dial Plate. The Back Plate Inscription beside the Saros dial (step 25b).
        let backCoverZ = Case.backCoverSpan.upperBound + BackLayout.backPlateBack - BackDialPointers.engravingMiddle
        let frontCoverZ = Case.frontCoverSpan.upperBound + BackDialPointers.engravingDepth / 2 - 0.01
        inscriptions = [
            .back: inscription("Back Plate Inscription", z: BackDialPointers.engravingMiddle,
                                   greek: { BackPlateInscription.lettering(drawing: $0) }, english: BackPlateInscription.englishLettering),
            .front: inscription("Parapegma Inscription", z: FrontDial.engravingMiddle,
                                    greek: { ParapegmaInscription.lettering(drawing: $0) }, english: ParapegmaInscription.englishLettering),
            .backCover: inscription("Back Cover Inscription", z: backCoverZ,
                                        greek: { BackCoverInscription.lettering(drawing: $0) }, english: BackCoverInscription.englishLettering),
            .frontCover: inscription("Front Cover Inscription", z: frontCoverZ,
                                         greek: { FrontCoverInscription.lettering(drawing: $0) }, english: FrontCoverInscription.englishLettering),
        ]
        labels = GearLabels(meshes: meshes, faces: gearFaces + frontGears.gearFaces + frontDial.gearFaces + crank.gearFaces)
        // The frame (`Frame`, step 22): the Main Plate, b1's brackets (each built at 12 o'clock
        // and turned to its place) and spacers, and the spacer under d2, all with the Main Plate.
        let mainPlate = Part(mesh: try meshes.add(FrameShape.mainPlate()), offset: SIMD3(0, 0, Float(BackLayout.mainPlateMiddle)))
        brackets = try Frame.brackets.map { (try meshes.add(FrameShape.bracket($0)), $0.direction * .pi / 180) }
        func strip(_ from: Double, _ to: Double, _ radii: ClosedRange<Double>, _ span: ClosedRange<Double>,
                   at center: PlanePoint) throws -> Part {
            Part(mesh: try meshes.add(FrameShape.strip(from: from, to: to, radii: radii, thickness: span.upperBound - span.lowerBound)),
                 offset: SIMD3(Float(center.x), Float(center.y), Float((span.lowerBound + span.upperBound) / 2)))
        }
        let spacers = try Frame.spacers.map {
            (try strip($0.from, $0.to, $0.radii, Frame.spacerSpan, at: BackLayout.axis("b").position), Material.bronze, "b1 spacer")
        }
        let arc = Frame.dSpacerArc
        let dSpacer = try strip(arc.from, arc.to, Frame.dSpacerRadii, Frame.dSpacerSpan, at: Frame.dSpacerCenter)
        // The bridge over d1 (`BridgeOverD1`, step 47): its two supports on the plate, and its
        // lost top with a leg down onto each support's insert, each built in place.
        func bridgePiece(along: ClosedRange<Double>, across: ClosedRange<Double>, _ span: ClosedRange<Double>) throws -> Part {
            let corners = BridgeOverD1.footprint(along: along, across: across).map { SIMD2($0.x, $0.y) }
            return Part(mesh: try meshes.add(Extrusion.mesh(of: Outline(outer: corners), thickness: span.upperBound - span.lowerBound)),
                        offset: SIMD3(0, 0, Float((span.lowerBound + span.upperBound) / 2)))
        }
        let d1Bridge = try BridgeOverD1.supportSpans.map {
            (try bridgePiece(along: $0, across: BridgeOverD1.acrossSpan, BridgeOverD1.supportSpan), Material.bronze, BridgeOverD1.support)
        } + [(try bridgePiece(along: BridgeOverD1.alongSpan, across: BridgeOverD1.acrossSpan, BridgeOverD1.topSpan), Material.bronze, BridgeOverD1.top)]
          + BridgeOverD1.insertSpans.map {
            (try bridgePiece(along: $0, across: BridgeOverD1.insertAcross, BridgeOverD1.legSpan), Material.bronze, BridgeOverD1.top)
        }
        // The case and what holds the plates in it (`Case`, step 23a), each mesh built in place;
        // the rivets, catches and catch bearings go with the front plates they fix.
        func placed(_ mesh: Mesh) throws -> Part { Part(mesh: try meshes.add(mesh), offset: .zero) }
        let rivet = try meshes.add(ShaftShape.mesh(radius: Case.rivetRadius,
                                                        length: Case.rivetSpan.upperBound - Case.rivetSpan.lowerBound))
        let rivets = [1.0, -1.0].map { side in
            (Part(mesh: rivet, offset: SIMD3(Float(Case.rivet.x), Float(side * Case.rivet.y),
                                             Float((Case.rivetSpan.lowerBound + Case.rivetSpan.upperBound) / 2))),
             Material.bronze, Connections.parapegmaRivet(lowerPlate: side < 0))
        }
        let catches = try Case.catches.flatMap { c in
            [(try placed(CaseShape.dialPlateCatch(c)), Material.bronze, Case.catchName(c)),
             (try placed(CaseShape.catchBearing(c)), Material.bronze, Case.catchBearingName(c))]
        }
        plates = [.main: [(mainPlate, .darkBronze, "Main Plate"), (dSpacer, .bronze, "d2 spacer")] + spacers + d1Bridge,
                  .woodenCase: [(try placed(CaseShape.box()), .wood, "case"),
                                (try placed(CaseShape.ledge()), .wood, "Back Plate ledge"),
                                (try placed(CaseShape.battens()), .wood, "Main Plate batten"),
                                (try placed(CaseShape.rails()), .wood, "Parapegma rail")],
                  .back: [(backPlate, .bronze, "Back Plate"),
                         ] + (try BackScalesShape.dials.filter { $0 != "callippic" }.map {
                              (try scale($0), Material.engraving, Connections.scale($0))
                          }) + [
                          (Part(mesh: try meshes.add(BackScalesShape.presumedFiducialMarks(
                                    width: BackDialLayout.engravingWidth, depth: BackDialPointers.engravingDepth)),
                                offset: SIMD3(0, 0, Float(BackDialPointers.engravingMiddle))),
                           .engraving, "Saros fiducial marks, reconstructed"),
                          (try scale("callippic"), .paleEngraving, Connections.scale("callippic"))],
                  .front: parapegmaPlates + rivets + catches,
                  // The covers (step 23b), each built in place.
                  .frontCover: [(try placed(CaseShape.frontCover()), .bronze, "Front Cover"),
                                (try placed(CaseShape.frontCoverMolding()), .bronze, "Front Cover molding")],
                  .backCover: [(try placed(CaseShape.backCover()), .bronze, "Back Cover")]
                      + (try Case.backCoverCatches.map { (try placed(CaseShape.backCoverCatch($0).bearing), .bronze, Case.backCoverCatchName($0)) })]
        // Drawn back, the bolt's end is level with the cover's edge, clear of the wall.
        backCoverBolts = try Case.backCoverCatches.map {
            (try placed(CaseShape.backCoverCatch($0).bolt), Case.backCoverCatchName($0), SIMD3(0, Float(-$0.side * Case.boltPast), 0))
        }
        // Fitted clear of every part drawn, whatever the window shows (`PartLabels`), the restored
        // letters the tint adds included, so a label never covers them (step 27e), and the words
        // in either language (step 27h), so labels stay put when the language changes.
        partLabels = PartLabels(meshes: meshes) { [unowned self] moment, options, plates in
            LetteringLanguage.allCases.flatMap { self.parts(at: moment, plates: plates, options: options, restored: true, lettering: $0) }
        }
    }

    /// The parts drawn: one train's or all, less those the evidence view hides, pulled apart by
    /// the exploded view (step 19a) from the parts left, so a train explodes on its own layers;
    /// with `labels`, each gear carrying its label (step 20b). `filter` (`PartFilter`, step 38a)
    /// leaves single parts out last, so hiding one never moves another. The exploded layout is
    /// worked out from the same parts at the epoch and kept while the date runs, so no part jumps
    /// as the gears turn (`ExplodedView.Layout`).
    public func shownParts(at moment: Moment, plates shown: Set<Plate> = Plate.shownByDefault,
                    options: ReconstructionOptions = .standard, evidence: EvidenceView = .standard,
                    train: Trains.Output? = nil, exploded: ExplodedView, labels: Bool = false,
                    lettering: LetteringLanguage = .greek, only filter: PartFilter = .all) -> [ScenePart] {
        func drawn(at moment: Moment) -> [ScenePart] {
            self.parts(at: moment, plates: shown, options: options, train: train, restored: evidence.restoresLetters,
                       lettering: lettering).filter(evidence.shows)
        }
        var parts = drawn(at: moment)
        if labels { parts = labeled(parts) }
        guard exploded.amount != 0 else { return parts.filter(filter.shows) }
        let key = ExplodedKey(plates: shown, options: options, evidence: evidence, train: train, lettering: lettering)
        if explodedLayout?.key != key {
            explodedLayout = (key, ExplodedView.Layout(drawn(at: Epoch.moment), bounds: meshes.bounds))
        }
        return exploded.parts(parts, laidOut: explodedLayout!.layout, bounds: meshes.bounds).filter(filter.shows)
    }

    /// The parts as guide mode shows them for `card` (`Spotlight`): unchanged with none, or for
    /// General help. Which parts the card lights is worked out once per card and options, as a
    /// train's are, not every frame.
    public func spotlit(_ parts: [ScenePart], card: GuideCard?, options: ReconstructionOptions) -> [ScenePart] {
        guard let card else { return parts }
        if spotlitParts?.card != card || spotlitParts?.options != options {
            spotlitParts = (card, options, card.spotlit(options: options))
        }
        guard let spotlit = spotlitParts!.spotlit else { return parts }
        return Spotlight.parts(parts, spotlit)
    }

    /// The last card's spotlight, kept while the card and options stay the same.
    private var spotlitParts: (card: GuideCard, options: ReconstructionOptions, spotlit: GuideCard.Spotlit?)?

    /// What the parts drawn depend on, besides the date: the exploded layout is kept while it
    /// stays the same.
    private struct ExplodedKey: Equatable {
        var plates: Set<Plate>, options: ReconstructionOptions, evidence: EvidenceView, train: Trains.Output?
        var lettering: LetteringLanguage
    }

    /// The last exploded layout, laid out at the epoch, with what it was laid out for.
    private var explodedLayout: (key: ExplodedKey, layout: ExplodedView.Layout)?

    /// The parts with each gear's label on it (`GearLabels`), and each plate's and bracket's
    /// (`PartLabels`).
    func labeled(_ parts: [ScenePart]) -> [ScenePart] {
        parts.map { part in
            var part = part
            part.label = labels.mesh(for: part.item.mesh)
                ?? (PartLabel.entry(part.name) != nil ? partLabels.mesh(for: part.item.mesh) : nil)
            return part
        }
    }

    /// Every part drawn at `moment`, or only one output's train with the shafts and tubes it turns
    /// on (`Trains.drawn`, step 17): the rest left out rather than dimmed, as the renderer draws
    /// nothing see-through.
    public func parts(at moment: Moment, plates shown: Set<Plate> = Plate.shownByDefault,
               options: ReconstructionOptions = .standard, train: Trains.Output?, restored: Bool = false,
               lettering: LetteringLanguage = .greek) -> [ScenePart] {
        let all = parts(at: moment, plates: shown, options: options, restored: restored, lettering: lettering)
        guard let train else { return all }
        // Which parts a train has doesn't change with the date: worked out once per train and
        // options, not every frame.
        if trainParts?.train != train || trainParts?.options != options {
            trainParts = (train, options, Trains.drawn(train, options: options))
        }
        let names = trainParts!.names
        return all.filter { names.contains($0.name) }
    }

    /// The last train's parts, kept while the train and options stay the same.
    private var trainParts: (train: Trains.Output, options: ReconstructionOptions, names: Set<String>)?

    /// Every part drawn at `moment`, with its class; with `restored`, the inscriptions' restored
    /// letters too (the Bronze and By Evidence looks, steps 27e, 55); the dials' words in `lettering` (step 27h).
    public func parts(at moment: Moment, plates shown: Set<Plate> = Plate.shownByDefault,
               options: ReconstructionOptions = .standard, restored: Bool = false,
               lettering: LetteringLanguage = .greek) -> [ScenePart] {
        var items = gears.map { gear in
            ScenePart(DrawItem(mesh: gear.part.mesh,
                               transform: Self.placed(gear.part.offset, turnedBy: BackGearAngles.angle(of: gear.label, at: moment)),
                               material: gear.isLost ? .paleBronze : .bronze),
                      gear.label)
        }
        for gear in moonGears {
            let center = LunarTable.center(of: gear.label, at: moment)
            items.append(ScenePart(DrawItem(mesh: gear.mesh,
                                            transform: Self.placed(SIMD3(Float(center.x), Float(center.y), gear.z),
                                                                   turnedBy: BackGearAngles.angle(of: gear.label, at: moment, options: options)),
                                            material: .bronze),
                                   gear.label))
        }
        for part in tableParts {
            let center = part.on == "k1 pin" ? LunarTable.pin(at: moment, options: options) : LunarTable.center(of: part.on, at: moment)
            items.append(ScenePart(DrawItem(mesh: part.mesh, transform: Self.placed(SIMD3(Float(center.x), Float(center.y), part.z), turnedBy: 0),
                                            material: .bronze), part.name))
        }
        // The slot's closing piece turns with k2, in its place at the slot's outer end.
        let k2Center = LunarTable.center(of: "k2", at: moment)
        items.append(ScenePart(DrawItem(mesh: slotPiece,
                                        transform: Self.placed(SIMD3(Float(k2Center.x), Float(k2Center.y), Float(BackLayout.middle(of: "k2"))),
                                                               turnedBy: BackGearAngles.angle(of: "k2", at: moment, options: options)),
                                        material: .bronze), LunarTable.closingPiece))
        let e = BackLayout.axis("e").position
        for (part, name) in [(k2Bridge, "k2 bridge"), (k2BridgeLug, "k2 bridge lug"),
                             (tableBlock, LunarTable.block), (tableBlockPeg, LunarTable.blockPeg)] {
            items.append(ScenePart(DrawItem(mesh: part.mesh,
                                            transform: Self.placed(SIMD3(Float(e.x), Float(e.y), part.offset.z),
                                                                   turnedBy: LunarTable.tableAngle(at: moment)),
                                            material: .bronze), name))
        }
        items += shafts.map { ScenePart(DrawItem(mesh: $0.part.mesh, transform: Self.placed($0.part.offset, turnedBy: 0), material: $0.material),
                                        $0.name) }
        items += pointers.items(at: moment, options: options)
        items += frontDial.items(at: moment, options: options)
        if shown.contains(.moonCylinder) { items += frontDial.cylinderItems(at: moment, options: options) }
        items += frontGears.items(at: moment, options: options, lettering: lettering)
        items += circularPlate.items(at: moment, showsPlate: shown.contains(.circular), options: options)
        items += crank.items(at: moment, knob: options.knob)
        if shown.contains(.front) { items += frontDial.plateItems(at: moment, options: options, lettering: lettering) }
        if shown.contains(.display) { items += frontDial.displayItems(at: moment, options: options, lettering: lettering) }
        if shown.isSuperset(of: [.earthDome, .moonCylinder]) { items += frontDial.domeItems(at: moment, options: options) }
        if shown.contains(.main) {
            items += brackets.map { ScenePart(DrawItem(mesh: $0.mesh, transform: Self.placed(.zero, turnedBy: $0.angle), material: .bronze),
                                              "b1 bracket") }
        }
        for plate in Plate.allCases where shown.contains(plate) {
            items += plates[plate, default: []].map {
                ScenePart(DrawItem(mesh: $0.part.mesh, transform: Self.placed($0.part.offset, turnedBy: 0), material: $0.material),
                          $0.name)
            }
            if plate == .backCover {
                items += backCoverBolts.map {
                    var bolt = ScenePart(DrawItem(mesh: $0.part.mesh, transform: Self.placed($0.part.offset, turnedBy: 0), material: .bronze),
                                         $0.name)
                    bolt.drawnBack = $0.back
                    return bolt
                }
            }
            func drawn(_ part: Part, _ name: String) -> ScenePart {
                ScenePart(DrawItem(mesh: part.mesh, transform: Self.placed(part.offset, turnedBy: 0), material: .engraving), name)
            }
            let inscription = inscriptions[plate].flatMap { found in self.inscription(on: plate, in: lettering).map { (found.name, $0) } }
            if let (name, parts) = inscription { items.append(drawn(parts.plain, name)) }
            if plate == .back {
                items += backDialWords(in: lettering).map {
                    ScenePart(DrawItem(mesh: $0.part.mesh, transform: Self.placed($0.part.offset, turnedBy: 0), material: $0.material),
                              $0.name)
                }
            }
            if restored, let (name, parts) = inscription { items.append(drawn(parts.restored, name + ", restored")) }
        }
        return items
    }

    /// The long inscription on `plate` in `language`, built the first time it is
    /// asked for; nil for a plate with none, or one the GPU couldn't take (left off and logged
    /// once, as a label is).
    private func inscription(on plate: Plate, in language: LetteringLanguage) -> (plain: Part, restored: Part)? {
        if let built = builtInscriptions[plate]?[language] { return built }
        guard let inscription = inscriptions[plate] else { return nil }
        guard let built = buildOnce("\(inscription.name) in \(language)", { try inscription.build(language) }) else { return nil }
        builtInscriptions[plate, default: [:]][language] = built
        return built
    }

    /// The back dials' words in `language`, built the first time they are asked for;
    /// none if the GPU couldn't take them, as `inscription(on:in:)`.
    private func backDialWords(in language: LetteringLanguage) -> [(part: Part, material: Material, name: String)] {
        if let built = builtBackDialWords[language] { return built }
        guard let built = buildOnce("the back dials' words in \(language)", { try buildBackDialWords(language) }) else { return [] }
        builtBackDialWords[language] = built
        return built
    }

    /// Builds some lettering, or logs why it couldn't be and doesn't try again.
    private func buildOnce<Built>(_ what: String, _ build: () throws -> Built) -> Built? {
        guard !failedLettering.contains(what) else { return nil }
        do {
            return try build()
        } catch {
            failedLettering.insert(what)
            // To standard error by its descriptor: C's `stderr` is a mutable global, which Swift 6
            // refuses on Linux.
            var line = "Antikythera: \(what) left off: \(error)\n"
            _ = line.withUTF8 { write(2, $0.baseAddress, $0.count) }
            return nil
        }
    }

    /// A part turned about its own +Z axis by `angle`, clockwise seen from the front, then moved to
    /// `offset`. The meshes' x, y plane is seen from +Z, where counterclockwise is the positive
    /// turn, so the sign flips.
    static func placed(_ offset: SIMD3<Float>, turnedBy angle: Double) -> Transform {
        var transform = Transform(turn: Float(-angle), about: [0, 0, 1])
        transform.columns.3 = SIMD4(offset, 1)
        return transform
    }
}
