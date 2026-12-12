import Geometry
import Mechanism
import Renderer
import simd

/// The gearing on b1's front, placed for a moment: the pillars and the Strap; the gears of the
/// Dragon Hand's, Mercury's and Venus's trains (`FrontGearing`); the arbors, the pin gears' disks
/// and pins, the followers; the mean Sun's bar on its block; the D-plate; the fixed tube and
/// Mercury's and Venus's tubes up to their rings; and the gears on the Circular Plate, whose other
/// parts `CircularPlate` draws. Everything turns with b1 except the fixed gears and the
/// followers, which go their own way. Where each part is and how far it has turned comes from
/// Mechanism (`FrontGearLayout`, `FrontGearAngles`); this only draws them. The mean Sun's and the
/// nodes' tubes reach on to the pointers, so `FrontDial` draws them.
///
/// Hypothetical parts are pale bronze (CLAUDE.md, "Code style for this project"), the Strap too,
/// though its class is reconstructed (`Evidence.Part.strap`): none survives, it is inferred from
/// the short pillars' shoulders [F2021-SI §5.2, §6.2.2]. r1 and its
/// disk, plate, arbor and rivets (Fragment D), Spoke D's block, Spoke C's bearing ring and the
/// pillars survive and are bronze; the pillars' pins and the arbor's cross pin, lost, are
/// reconstructed from their holes and bronze too (step 36). The Dragon Hand's train
/// is drawn only when the hand is fitted.
@MainActor
struct FrontGearTrains {
    private struct Part {
        let mesh: MeshHandle
        let z: Double
        let material: Material
        /// Its name in `Connections`, which gives its evidence class.
        let name: String
    }

    private let gears: [(label: String, part: Part, group: FrontGearing.Group)]
    /// The gears' faces, for their labels (step 20b).
    let gearFaces: [GearLabels.Face]
    private let arbors: [(arbor: FrontGearLayout.Arbor, part: Part)]
    private let disks: [Planet.Name: Part]
    private let pins: [Planet.Name: Part]
    /// Fragment D's arbor, its cross pin and the rivets joining Venus's disk to r1: all turn with r1.
    private let r1Arbor: Part, r1Pin: Part, r1Rivets: Part
    private let followers: [Planet.Name: (arm: Part, hub: Part)]
    /// Turning with b1, unturned on it: the pillars (each at its place), the Strap and the D-plate
    /// (along the Strap), the bar (along Spoke D) and its block.
    private let pillars: [(position: PlanePoint, parts: [Part])]
    private let strap: Part, dPlate: Part, bar: Part, barHub: Part, block: Part
    /// The bar's forked end astride the block, and the pin through both (step 38).
    private let barFork: Part, barPin: Part
    /// The letters "ME" engraved on the D-plate's face against the Strap (step 36).
    private let dPlateLetters: [LetteringLanguage: Part]
    /// The fixings on b1's spokes (step 16b): the central disk and its rivets, Spoke C's bearing
    /// ring where it stands out past the spoke (step 36), Spoke C's raised
    /// flat with Venus's bracket (post and arm, along Spoke C), and Mercury's pipe, which turns
    /// with its 72.
    private let centralDisk: Part, spokeRivet: Part, spokeCFlat: Part, spokeCRing: Part, bracketPost: Part, bracketArm: Part
    private let mercuryPipe: Part
    /// On the central axis, still or turning: drawn unturned.
    private let tubes: [(tube: FrontGearLayout.Tube, part: Part)]

    init(renderer: FrameRenderer) throws {
        // A superior planet's slot gear has its slot cut along tooth 0; its pin gear is a solid
        // disc, so the pin near its rim stands on metal (step 7e).
        let slotGears = Dictionary(uniqueKeysWithValues: FrontGearing.superiorPlanets.map { (FrontGearing.superiorTrain($0).slotGear, $0) })
        let pinGears = Dictionary(uniqueKeysWithValues: FrontGearing.superiorPlanets.map { (FrontGearing.superiorTrain($0).pinGear, $0) })
        var gearFaces: [GearLabels.Face] = []
        gears = try FrontGearing.gears.filter { $0.group != .meanSun }.map { gear in
            let spec = gear.spec
            let mesh: MeshHandle, outline: Outline
            if let planet = slotGears[spec.label] {
                // A slot gear on its stud's hub would have a bore for the hub (none since step 39).
                let bore = CircularPlateLayout.pinGearIsOnHub(planet) ? nil : CircularPlateLayout.studHubRadius(planet)
                mesh = try renderer.upload(GearShape.mesh(for: spec, slot: CircularPlateLayout.slot(planet),
                                                          width: CircularPlateLayout.slotWidth, bore: bore))
                outline = GearShape.outline(for: spec, slot: CircularPlateLayout.slot(planet), width: CircularPlateLayout.slotWidth, bore: bore)
            } else if spec.label == "r1" {
                // Fragment D's gear has a square hole for its arbor's squared end (step 36).
                mesh = try renderer.upload(FragmentDShape.gear(spec))
                outline = FragmentDShape.gearOutline(spec)
            } else {
                let spokes = pinGears[spec.label].map { planet in
                    // A pin gear on its stud's hub (all three since step 39) has a bore for the hub.
                    CircularPlateLayout.pinGearIsOnHub(planet)
                        ? SpokeLayout(rimInnerRadius: CircularPlateLayout.studHubRadius(planet), spokeWidth: 0, hubRadius: 0, count: 0)
                        : nil
                } ?? SpokeLayout.ring(for: spec)
                if FrontGearLayout.onThePipesSquare.contains(spec.label) {
                    // A fixed gear is planted on the fixed tube's square (step 46): its hole is
                    // that square, turned back by the angle the gear is drawn at, so it stays
                    // square to the plate as the tube's is.
                    var holed = GearShape.outline(for: spec, spokes: nil)
                    let turn = FrontGearAngles.angle(of: spec.label, at: Epoch.moment), half = FrontGearLayout.fixedPipeSquare / 2
                    holed.holes.append(Outline.rectangle(minX: -half, maxX: half, minY: -half, maxY: half).reversed().map {
                        SIMD2($0.x * cos(turn) - $0.y * sin(turn), $0.x * sin(turn) + $0.y * cos(turn))
                    })
                    outline = holed
                    mesh = try renderer.upload(Extrusion.mesh(of: outline, thickness: spec.thickness))
                } else {
                    // A gear on the central axis has a hole for its tube (step 32).
                    let bore = FrontGearLayout.centralBore(of: spec.label)
                    mesh = try renderer.upload(GearShape.mesh(for: spec, spokes: spokes, bore: bore))
                    outline = GearShape.outline(for: spec, spokes: spokes, bore: bore)
                }
            }
            // A label keeps clear of what passes through its gear: its tube, its arbor, or for
            // Mercury's 72 and 89 the pipe they turn on.
            let arbor = FrontGearLayout.arbor(of: spec.label)
            let through = FrontGearLayout.centralBore(of: spec.label)
                ?? (arbor == "Mercury" ? FrontGearLayout.pipeRadius : arbor.map(FrontGearLayout.radius(ofArbor:)))
                ?? FrontGearLayout.arborRadius
            var face = GearLabels.Face(mesh: mesh, spec: spec, outline: outline, clearOf: through)
            // The fixed 56's front lies against the Sub-Plate it is riveted to
            // (`CircularPlateLayout.subPlateSpan` begins at its layer's top): only its back shows.
            if spec.label == "fixed gear 56" { face.faces = [true] }
            gearFaces.append(face)
            return (spec.label, Part(mesh: mesh, z: FrontGearLayout.middle(ofGear: spec.label),
                                     material: spec.isLost ? .paleBronze : .bronze, name: spec.label), gear.group)
        }
        self.gearFaces = gearFaces
        // r1's arbor is Fragment D's, drawn with its pin and rivets below.
        arbors = try FrontGearLayout.arbors.filter { $0.name != "r1" }.map { arbor in
            (arbor, Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontGearLayout.radius(ofArbor: arbor.name),
                                                                   length: arbor.span.upperBound - arbor.span.lowerBound)),
                         z: (arbor.span.lowerBound + arbor.span.upperBound) / 2, material: .paleBronze, name: Connections.arbor(arbor.name)))
        }
        var disks: [Planet.Name: Part] = [:], pins: [Planet.Name: Part] = [:]
        var followers: [Planet.Name: (arm: Part, hub: Part)] = [:]
        for planet in [Planet.Name.mercury, .venus] {
            let diskLayer = FrontGearLayout.diskLayer(planet), followerLayer = FrontGearLayout.followerLayer(planet)
            // Venus's disk is Fragment D's: bronze, as r1, with the square hole its arbor's end fills.
            let disk = planet == .venus
                ? FragmentDShape.disk(radius: FrontGearLayout.diskRadius(planet), thickness: diskLayer.thickness)
                : RingShape.mesh(inner: FrontGearLayout.arborRadius, outer: FrontGearLayout.diskRadius(planet), thickness: diskLayer.thickness)
            disks[planet] = Part(mesh: try renderer.upload(disk),
                                 z: FrontGearLayout.middle(of: diskLayer), material: planet == .venus ? .bronze : .paleBronze,
                                 name: Connections.planetPart(planet, "disk"))
            // The pin reaches from the disk's back face to the follower's.
            let from = FrontGearLayout.middle(of: followerLayer) - followerLayer.thickness / 2
            let to = FrontGearLayout.middle(of: diskLayer) - diskLayer.thickness / 2
            pins[planet] = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontGearLayout.pinRadius, length: to - from)),
                                z: (from + to) / 2, material: .paleBronze, name: Connections.planetPart(planet, "pin"))
            let follower = FrontGearLayout.follower(planet)
            let tube: FrontGearLayout.Tube = planet == .venus ? .venus : .mercury
            followers[planet] = (
                Part(mesh: try renderer.upload(FollowerShape.arm(follower, thickness: followerLayer.thickness)),
                     z: FrontGearLayout.middle(of: followerLayer), material: .paleBronze, name: Connections.planetPart(planet, "follower")),
                Part(mesh: try renderer.upload(FollowerShape.hub(follower, tubeRadius: FrontGearLayout.tubeRadius(tube),
                                                                 thickness: followerLayer.thickness)),
                     z: FrontGearLayout.middle(of: followerLayer), material: .paleBronze, name: Connections.planetPart(planet, "follower")))
        }
        self.disks = disks
        self.pins = pins
        self.followers = followers
        // Fragment D's arbor and the three rivets survive: bronze. Its cross pin is reconstructed
        // from the hole. All three are built at their depths, so they are placed at z = 0.
        r1Arbor = Part(mesh: try renderer.upload(FragmentDShape.arbor()), z: 0, material: .bronze, name: Connections.arbor("r1"))
        r1Pin = Part(mesh: try renderer.upload(FragmentDShape.pin()), z: 0, material: .bronze, name: Connections.r1ArborPin)
        r1Rivets = Part(mesh: try renderer.upload(FragmentDShape.rivets()), z: 0, material: .bronze, name: Connections.venusDiskRivet)

        // The pillars: the full section up to the shoulder the plate sits on, then a tenon through
        // the plate, its end pierced for the retaining pin that holds the plate down
        // [F2021-SI §5.2] (step 36). The pins are lost: reconstructed from the holes.
        let b1Front = FrontGearLayout.b1Front
        let longCount = FrontLayout.longPillars.count
        pillars = try (FrontLayout.longPillars + FrontLayout.shortPillars).enumerated().map { index, pillar in
            let name = index < longCount ? "long pillar" : "short pillar"
            let body = try renderer.upload(PlateShape.mesh(minX: -pillar.width / 2, maxX: pillar.width / 2, minY: -pillar.depth / 2,
                                                           maxY: pillar.depth / 2, thickness: pillar.shoulderHeight))
            let tenonHeight = pillar.height - pillar.shoulderHeight
            let tenon = try renderer.upload(PiercedLugShape.mesh(baseLength: pillar.tenonDepth, topLength: pillar.tenonDepth,
                                                                 depth: pillar.tenonWidth, height: tenonHeight,
                                                                 holeDiameter: FrontLayout.pillarPinHole,
                                                                 holeHeight: pillar.pinHoleHeight - pillar.shoulderHeight))
            let pin = try renderer.upload(ShaftShape.crosswise(radius: FrontLayout.pillarPinDiameter / 2, length: pillar.pinLength))
            return (pillar.position, [Part(mesh: body, z: b1Front + pillar.shoulderHeight / 2, material: .bronze, name: name),
                                      Part(mesh: tenon, z: b1Front + pillar.shoulderHeight + tenonHeight / 2, material: .bronze,
                                           name: name),
                                      Part(mesh: pin, z: b1Front + pillar.pinHoleHeight, material: .bronze,
                                           name: Connections.pillarPin(long: pillar.isLong))])
        }
        // The Strap has a hole over the end of r1's arbor, whose tip and pin end inside it, and
        // Fragment D's plate (bronze) the round hole the arbor turns in (step 36).
        let r1 = FrontGearLayout.center(of: "r1")
        strap = Part(mesh: try renderer.upload(Self.strapMesh(holeOver: r1)),
                     z: FrontGearLayout.strapMiddle, material: .paleBronze, name: "Strap")
        dPlate = Part(mesh: try renderer.upload(Self.dPlateMesh(bearingAt: r1)),
                      z: FrontGearLayout.middle(of: .dPlate), material: .bronze, name: "D-plate")
        let engraved = BackDialPointers.engravingDepth
        dPlateLetters = try Dictionary(uniqueKeysWithValues: LetteringLanguage.allCases.map { language in
            (language, Part(mesh: try renderer.upload(LetteringShape.mesh([FragmentD.letters(language)], depth: engraved)),
                            // Sunk into the face but for 0.01 mm, half the hair between the
                            // plate and the Strap soldered over it (step 38; until then they
                            // stood 0.05 mm proud, as the dials' engraving does).
                            z: FrontGearLayout.middle(of: .dPlate) + FrontGearLayout.Layer.dPlate.thickness / 2 - engraved / 2 + 0.01,
                            material: .engraving, name: Connections.dPlateLetters))
        })
        let barLayer = FrontGearLayout.Layer.meanSunBar
        let hubRadius = FrontGearLayout.tubeRadius(.meanSun) + 1.0  // chosen (step 7c)
        bar = Part(mesh: try renderer.upload(PlateShape.mesh(minX: -FrontGearLayout.barWidth / 2, maxX: FrontGearLayout.barWidth / 2,
                                                             minY: hubRadius - 0.5, maxY: FrontGearLayout.barFork.along.lowerBound,
                                                             thickness: barLayer.thickness)),
                   z: FrontGearLayout.middle(of: barLayer), material: .paleBronze, name: "mean Sun bar")
        barHub = Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontGearLayout.tubeRadius(.meanSun), outer: hubRadius,
                                                               thickness: barLayer.thickness)),
                      z: FrontGearLayout.middle(of: barLayer), material: .paleBronze, name: "mean Sun bar")
        // The bar's end: a cheek either side of the block and the piece joining them over its
        // top, built at their depths (placed at z = 0). The pin, lost, is reconstructed from
        // the block's hole: bronze, as the pillars' pins.
        barFork = Part(mesh: try renderer.upload(MeanSunBarShape.fork()), z: 0, material: .paleBronze, name: Connections.barFork)
        barPin = Part(mesh: try renderer.upload(ShaftShape.crosswise(radius: FrontGearLayout.barPinDiameter / 2,
                                                                     length: FrontGearLayout.barPinLength)),
                      z: FrontGearLayout.barPinMiddle, material: .bronze, name: Connections.barPin)
        // Spoke D's block survives: bronze. Its length runs along the spoke, its hole across.
        let size = FrontGearLayout.blockSize, hole = FrontGearLayout.blockHole
        block = Part(mesh: try renderer.upload(PiercedLugShape.mesh(baseLength: size.length, topLength: size.topLength, depth: size.depth,
                                                                    height: size.height, holeDiameter: hole.diameter,
                                                                    holeHeight: hole.height)),
                     z: b1Front + size.height / 2, material: .bronze, name: "pierced block")
        // b1's central disk and its rivets, and Spoke C's flat, survive: bronze. The bracket
        // and Mercury's pipe are part of hypothetical trains: pale.
        let disk = FrontGearLayout.centralDiskThickness, rivetHeight = FrontGearLayout.stackBottom - b1Front
        centralDisk = Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontGearLayout.centralDiskHole,
                                                                    outer: FrontGearLayout.centralDiskRadius, thickness: disk)),
                           z: b1Front + disk / 2, material: .bronze, name: "central disk")
        spokeRivet = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontGearLayout.spokeRivetRadius, length: rivetHeight)),
                          z: b1Front + rivetHeight / 2, material: .bronze, name: "spoke rivet")
        let flat = FrontGearLayout.flat(onSpoke: 2)
        spokeCFlat = Part(mesh: try renderer.upload(PlateShape.mesh(minX: -flat.width / 2, maxX: flat.width / 2, minY: -flat.length / 2,
                                                                    maxY: flat.length / 2, thickness: flat.height)),
                          z: b1Front + flat.height / 2, material: .bronze, name: "raised flat area")
        // The ring Spoke C's hole sits in is wider than the spoke: its two sides show, from the
        // back of b1 to 0.6 mm below its front [FJ2012 §2.6] (step 36).
        let ring = GearSpec.spokeCRing, ringDepth = GearSpec.b1.thickness - ring.belowFront
        spokeCRing = Part(mesh: try renderer.upload(GearShape.ringEars(radius: ring.diameter / 2, spokeWidth: GearSpec.b1.spokeWidth!,
                                                                       thickness: ringDepth)),
                          z: -b1Front + ringDepth / 2, material: .bronze, name: "Spoke C bearing ring")
        let bracket = FrontGearLayout.venusBracket
        let side = bracket.postSide / 2, postLength = bracket.postSpan.upperBound - bracket.postSpan.lowerBound
        bracketPost = Part(mesh: try renderer.upload(PlateShape.mesh(minX: -side, maxX: side, minY: -side, maxY: side, thickness: postLength)),
                           z: (bracket.postSpan.lowerBound + bracket.postSpan.upperBound) / 2, material: .paleBronze, name: "Venus bracket")
        let armWidth = bracket.armWidth / 2
        bracketArm = Part(mesh: try renderer.upload(PlateShape.mesh(minX: -armWidth, maxX: armWidth, minY: bracket.arm.lowerBound,
                                                                    maxY: bracket.arm.upperBound,
                                                                    thickness: bracket.armSpan.upperBound - bracket.armSpan.lowerBound)),
                          z: (bracket.armSpan.lowerBound + bracket.armSpan.upperBound) / 2, material: .paleBronze, name: "Venus bracket")
        let pipe = FrontGearLayout.mercuryPipe
        mercuryPipe = Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontGearLayout.arborRadius, outer: FrontGearLayout.pipeRadius,
                                                                    thickness: pipe.span.upperBound - pipe.span.lowerBound)),
                           z: (pipe.span.lowerBound + pipe.span.upperBound) / 2, material: .paleBronze, name: "Mercury pipe")
        var tubes = try [FrontGearLayout.Tube.mercury, .venus].map { tube in
            let from = FrontGearLayout.tubeStart(tube), to = FrontDial.armMiddle(tube == .mercury ? "mercury" : "venus")
            return (tube, Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontGearLayout.tubeBore(tube),
                                                                        outer: FrontGearLayout.tubeRadius(tube), thickness: to - from)),
                               z: (from + to) / 2, material: .paleBronze, name: Connections.tube(tube)))
        }
        // The fixed tube survives in Fragment A: bronze (step 45). Round from the Main Plate, then
        // square on to its end, the square's sides along x and y, square to the plate (step 46).
        let bore = FrontGearLayout.tubeBore(.fixed), squared = FrontGearLayout.fixedPipeSquareStart
        let back = FrontGearLayout.tubeStart(.fixed), front = FrontGearLayout.fixedTubeEnd
        let round = try renderer.upload(RingShape.mesh(inner: bore, outer: FrontGearLayout.fixedPipeRadius, thickness: squared - back))
        let square = try renderer.upload(RingShape.square(side: FrontGearLayout.fixedPipeSquare, inner: bore, thickness: front - squared))
        tubes += [(.fixed, Part(mesh: round, z: (back + squared) / 2, material: .bronze, name: Connections.tube(.fixed))),
                  (.fixed, Part(mesh: square, z: (squared + front) / 2, material: .bronze, name: Connections.tube(.fixed)))]
        self.tubes = tubes
    }

    /// A point on b1 unturned, in the frame the Strap and the D-plate are built in: y along the
    /// Strap's axis, x across it, so a mesh turned by `FrontLayout.strapDirection` has it in place.
    static func onStrap(_ point: PlanePoint) -> SIMD2<Double> {
        let place = FrontLayout.strapCoordinates(of: point)
        return SIMD2(place.across, place.along)
    }

    /// The Strap, with its central hole for the tubes, a hole over `point` for the end of
    /// r1's arbor, and the two holes Mercury's idler's and pin gear's arbors turn in (step 38).
    static func strapMesh(holeOver point: PlanePoint) -> Mesh {
        let halfWidth = FrontLayout.strapWidth / 2, halfLength = FrontLayout.strapLength / 2
        return PlateShape.mesh(minX: -halfWidth, maxX: halfWidth, minY: -halfLength, maxY: halfLength, thickness: FrontLayout.strapThickness,
                               holes: [(SIMD2(0, 0), FrontGearLayout.strapHole), (onStrap(point), FragmentD.strapHoleRadius)]
                                   + FrontGearLayout.strapBearings.map { (onStrap($0), FrontGearLayout.strapBearing) })
    }

    /// The D-plate, round about `point` with the round hole there that r1's arbor turns in, and
    /// its lobe about the idler 26's axis (step 38). Built in the Strap's frame, as the Strap is.
    static func dPlateMesh(bearingAt point: PlanePoint) -> Mesh {
        FragmentDShape.plate(roundEnd: onStrap(point), lobe: onStrap(FrontGearLayout.center(of: "Venus 26")))
    }

    func items(at moment: Moment, options: ReconstructionOptions, lettering: LetteringLanguage = .greek) -> [ScenePart] {
        let b1 = MainDrive.angle(at: moment) * 180 / .pi
        func onB1(_ p: PlanePoint, _ part: Part, turned degrees: Double = 0) -> ScenePart {
            let c = p.turned(b1)
            return ScenePart(DrawItem(mesh: part.mesh, transform: MechanismScene.placed(SIMD3(Float(c.x), Float(c.y), Float(part.z)),
                                                                                      turnedBy: (b1 + degrees) * .pi / 180),
                                      material: part.material), part.name)
        }
        func placed(_ part: Part, at p: PlanePoint, turnedBy angle: Double) -> ScenePart {
            ScenePart(DrawItem(mesh: part.mesh, transform: MechanismScene.placed(SIMD3(Float(p.x), Float(p.y), Float(part.z)), turnedBy: angle),
                               material: part.material), part.name)
        }
        let origin = PlanePoint(x: 0, y: 0)
        var items: [ScenePart] = []
        for gear in gears where gear.group != .nodes || options.dragonHand {
            let c = FrontGearAngles.center(of: gear.label, at: moment)
            items.append(placed(gear.part, at: c, turnedBy: FrontGearAngles.angle(of: gear.label, at: moment, options: options)))
        }
        for (arbor, part) in arbors where arbor.name != "Nodes" || options.dragonHand {
            items.append(onB1(arbor.position, part))
        }
        for planet in [Planet.Name.mercury, .venus] {
            let gear = FrontGearing.pinGear(planet)!
            let c = FrontGearAngles.center(of: gear, at: moment)
            items.append(placed(disks[planet]!, at: c, turnedBy: FrontGearAngles.angle(of: gear, at: moment)))
            if planet == .venus {
                for part in [r1Arbor, r1Pin, r1Rivets] {
                    items.append(placed(part, at: c, turnedBy: FrontGearAngles.angle(of: gear, at: moment)))
                }
            }
            let pin = FrontGearAngles.pin(planet, at: moment, options: options)
            items.append(placed(pins[planet]!, at: pin, turnedBy: 0))
            let direction = FrontGearAngles.follower(planet, at: moment, options: options) * .pi / 180
            for part in [followers[planet]!.arm, followers[planet]!.hub] {
                items.append(placed(part, at: origin, turnedBy: direction))
            }
        }
        for pillar in pillars {
            // Each pillar's depth runs along its radius.
            let outward = FrontGearAngles.direction(of: pillar.position)
            items += pillar.parts.map { onB1(pillar.position, $0, turned: outward) }
        }
        items.append(onB1(origin, strap, turned: FrontLayout.strapDirection))
        items.append(onB1(origin, dPlate, turned: FrontLayout.strapDirection))
        items.append(onB1(origin, dPlateLetters[lettering]!, turned: FrontLayout.strapDirection))
        let spokeD = FrontGearLayout.spokeDirection(3)
        items.append(onB1(origin, bar, turned: spokeD))
        items.append(onB1(origin, barFork, turned: spokeD))
        items.append(onB1(origin, barHub))
        items.append(onB1(FrontGearLayout.meanSunBlock, barPin, turned: spokeD))
        items.append(onB1(FrontGearLayout.meanSunBlock, block, turned: spokeD))
        items += tubes.map { onB1(origin, $0.part) }
        items.append(onB1(origin, centralDisk))
        items += FrontGearLayout.spokeRivets.map { onB1($0, spokeRivet) }
        let spokeC = FrontGearLayout.spokeDirection(2)
        let bracket = FrontGearLayout.venusBracket
        items.append(onB1(bracket.post, spokeCFlat, turned: spokeC))
        items.append(onB1(FrontGearLayout.center(of: "Venus 44"), spokeCRing, turned: spokeC))
        items.append(onB1(bracket.post, bracketPost, turned: spokeC))
        items.append(onB1(origin, bracketArm, turned: spokeC))
        let pipeAxis = FrontGearAngles.center(of: "Mercury 72", at: moment)
        items.append(placed(mercuryPipe, at: pipeAxis, turnedBy: FrontGearAngles.angle(of: "Mercury 72", at: moment, options: options)))
        return items
    }
}
