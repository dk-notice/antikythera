#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Where the gearing on b1's front sits: each gear's axis on b1 unturned (it turns with b1), the
/// layers front to back between b1 and the Strap, and the parts that aren't gears (the mean Sun's
/// bar on Spoke D's block, the pin gears' disks and pins, the followers, the D-plate, the tubes).
/// Built in step 7c (docs/features/front-gearing.md). Positions are `PlanePoint`s seen from the
/// front, depths millimeters along +Z from b1's middle (CLAUDE.md, "Units").
///
/// The axes come from b1's spokes [F2021-SI Fig. S12] and the pin distances [F2021-SI Table S9];
/// the pin gears stand over their spokes, Mercury's over Spoke B and Venus's over Spoke D
/// [F2021-SI Fig. S21a, Fig. S22 caption]; each idler where it meshes both neighbors, on the side towards the center,
/// as Fig. S21 draws them. No paper gives the order of the layers: it is chosen here so the
/// outputs nest in the published order (mean Sun, nodes, Mercury, Venus, from the back
/// [F2021-SI §6.2.3]) and nothing collides (`FrontGearLayoutTests`).
public enum FrontGearLayout {
    // MARK: Axes

    /// The direction of b1's spoke `index` (A = 0, B, C, D) unturned, degrees clockwise from 12.
    public static func spokeDirection(_ index: Int) -> Double {
        GearSpec.b1.firstSpoke * 180 / .pi + 90 * Double(index)
    }

    static let center = PlanePoint.origin
    /// Mercury's 72 + 89, joined by a pipe that turns on a fixed arbor standing in the middle of
    /// Spoke A's depressed flat, 31.6 mm out [F2021-SI Fig. S12a, p.37, §6.2.8].
    static let mercuryArbor = center.moved(flat(onSpoke: 0).radius, clockwiseFromTwelve: spokeDirection(0))  // [F2021-SI Fig. S12a]
    /// The nodes' 62 + 64 in Spoke B's bearing, 27.0 mm out [F2021-SI Fig. S12b, p.25].
    static let nodesArbor = center.moved(GearSpec.b1.bearings[0].radius, clockwiseFromTwelve: spokeDirection(1))
    /// Venus's 44 + 34 in Spoke C's bearing, 25.6 mm out [F2021-SI Fig. S12c, p.36].
    static let venusArbor = center.moved(GearSpec.b1.bearings[1].radius, clockwiseFromTwelve: spokeDirection(2))
    /// The pin gears, their axes at the distance i from the center [F2021-SI Table S9], each over
    /// its spoke: Mercury's disk is "above Spoke B" and Venus's "above Spoke D" [F2021-SI Fig. S22
    /// caption], as the plan draws them [F2021-SI Fig. S21a], the outputs "aligned with the
    /// cardinal directions, defined by the spokes on b1" [F2021-SI §6.2.5]. So both stand 11°
    /// clockwise of the Strap's center line, under the Strap but off its middle (step 38; from
    /// step 7c they stood on that line).
    static let mercuryPinGear = center.moved(Planet.Train.of(.mercury).baseDistance, clockwiseFromTwelve: spokeDirection(1))
    static let venusPinGear = center.moved(Planet.Train.of(.venus).baseDistance, clockwiseFromTwelve: spokeDirection(3))
    /// The idlers, each where it meshes both neighbors, nearer the center [F2021-SI Fig. S21].
    static let mercuryIdler = towardsCenter("Mercury 40", mercuryArbor, distance("Mercury 89", "Mercury 40"),
                                            mercuryPinGear, distance("Mercury 40", "Mercury 20"))
    static let venusIdler = towardsCenter("Venus 26", venusArbor, distance("Venus 34", "Venus 26"),
                                          venusPinGear, distance("Venus 26", "r1"))
    /// b1's measured flat on spoke `index` (`GearSpec.b1.flats`).
    public static func flat(onSpoke index: Int) -> GearSpec.SpokeFlat {
        GearSpec.b1.flats.first { $0.spoke == index }!
    }

    /// The mean Sun's bar is pinned to the pierced block on Spoke D, 31.8 mm out [F2021-SI Fig. S12d, §6.2.6].
    public static let meanSunBlockRadius = 31.8  // [F2021-SI Fig. S12d]
    public static let meanSunBlock = center.moved(meanSunBlockRadius, clockwiseFromTwelve: spokeDirection(3))
    /// The block: 5.0 mm high, 5.5 mm long at its base tapering to 5.0 mm at its top, 3.4 mm deep
    /// [F2021-SI Fig. S12d]. Its length is taken along the spoke, as the lug lies in that
    /// figure's photograph (read off the picture: the text doesn't say).
    public static let blockSize = (height: 5.0, length: 5.5, topLength: 5.0, depth: 3.4)  // [F2021-SI Fig. S12d]
    /// The hole through the block, "pierced to accommodate a fixing pin" [F2021-SI §6.2.6]:
    /// 1.4 mm across, centered 2.3 mm from the bottom [F2021-SI Fig. S12d], through the block's
    /// depth, so across the spoke.
    public static let blockHole = (diameter: 1.4, height: 2.3)  // [F2021-SI Fig. S12d]

    /// Added to two pitch radii where the paper doesn't fix the distance: as behind b1.
    static func distance(_ a: String, _ b: String) -> Double {
        FrontGearing.gear(a).spec.pitchRadius + FrontGearing.gear(b).spec.pitchRadius + BackLayout.meshAllowance
    }

    static func towardsCenter(_ name: String, _ a: PlanePoint, _ toA: Double, _ b: PlanePoint, _ toB: Double) -> PlanePoint {
        let left = BackLayout.meeting(name, a, toA, b, toB, left: true)
        let right = BackLayout.meeting(name, a, toA, b, toB, left: false)
        return left.distance(to: center) < right.distance(to: center) ? left : right
    }

    /// Each gear's axis on b1 unturned.
    public static func center(of gear: String) -> PlanePoint {
        switch gear {
        case "fixed gear 51", "fixed gear 49", "Nodes output gear 48", "b0": center
        case "Mercury 72", "Mercury 89": mercuryArbor
        case "Mercury 40": mercuryIdler
        case "Mercury 20": mercuryPinGear
        case "Venus 44", "Venus 34": venusArbor
        case "Venus 26": venusIdler
        case "r1": venusPinGear
        case "Nodes 62", "Nodes 64": nodesArbor
        default:
            if let p = CircularPlateLayout.center(of: gear) { p } else { preconditionFailure("FrontGearLayout: no axis for \(gear)") }
        }
    }

    /// The pin gear's axis of an inferior planet on b1 unturned.
    public static func pinGearCenter(_ planet: Planet.Name) -> PlanePoint {
        guard let gear = FrontGearing.pinGear(planet) else { preconditionFailure("FrontGearLayout: \(planet) has no pin gear on b1") }
        return center(of: gear)
    }

    // MARK: Layers

    /// The layers from b1 to the Strap, back to front, each with its thickness. Three gears share
    /// the first layer because 51 drives both 72 and 44; the follower of each planet lies behind
    /// its disk, the pin reaching back into it [F2021 Fig. 5c]; Venus's disk lies on r1 and the
    /// D-plate, which Venus's gears turn in, on the Strap (`joinedGap`). Mercury's follower and Venus's swing only
    /// over their own ends of b1 (`followerSwing`), so they don't meet the other planet's gears.
    public enum Layer: Int, CaseIterable, Sendable {
        case fixedGears, nodesInput, meanSunBar, nodesOutput, mercuryFollower, mercuryDisk, mercuryGears,
             venusFollower, venusDisk, venusGears, dPlate

        /// Gears are as thick as `GearSpec.hypothetical`'s, r1 as measured; the Venus disk and the
        /// D-plate 1.0 mm [F2021-SI p.37], Mercury's disk likewise [F2021-SI §6.2.2]; the bar and
        /// followers chosen.
        public var thickness: Double {
            switch self {
            case .fixedGears, .nodesInput, .nodesOutput, .mercuryGears: 1.3      // [FJ2012] mean thickness, as GearSpec.hypothetical
            case .venusGears: FrontGearing.r1.thickness                         // [F2021-SI Table S8]
            case .venusDisk, .dPlate: 1.0                                       // [F2021-SI p.36]
            case .mercuryDisk: 1.0                                              // "the planetary disks" [F2021-SI §6.2.2]
            case .meanSunBar: 1.5                                               // chosen: not published (step 7c)
            case .mercuryFollower, .venusFollower: 0.8                          // chosen: not published (step 7c)
            }
        }
    }

    /// Each gear's layer.
    public static func layer(of gear: String) -> Layer {
        switch gear {
        case "fixed gear 51", "Mercury 72", "Venus 44": .fixedGears
        case "fixed gear 49", "Nodes 62": .nodesInput
        case "Nodes 64", "Nodes output gear 48": .nodesOutput
        case "Mercury 89", "Mercury 40", "Mercury 20": .mercuryGears
        case "Venus 34", "Venus 26", "r1": .venusGears
        default: preconditionFailure("FrontGearLayout: no layer for \(gear)")
        }
    }

    /// b1's front face, and the space in front of it the gearing starts from: the central disk
    /// joining the spokes and its rivets stand 1.2 mm proud [F2021-SI §6.2.2].
    public static let b1Front = GearSpec.b1.thickness / 2
    public static let stackBottom = b1Front + 1.2  // [F2021-SI §6.2.2]
    /// The Strap's back face, on the short pillars' shoulders [F2021-SI §6.2.2].
    public static let strapBack = b1Front + FrontLayout.shortPillars[0].shoulderHeight
    public static let strapMiddle = strapBack + FrontLayout.strapThickness / 2

    /// Between two parts the text joins: Venus's disk and r1, "riveted together" [F2021-SI
    /// §5.4], and the D-plate and the Strap, "soldered" [F2021-SI §5.4, §5.5.1]. Not true
    /// contact, only a hair (chosen), as between the packed back gears (`BackLayout`, step 33):
    /// each face keeps its own place in the exploded view and the cutaway (step 38).
    public static let joinedGap = 0.02  // chosen (step 38), as BackLayout's hair (step 33)

    /// The gap in front of a layer: a hair where it is joined to what stands in front of it,
    /// `layerGap` elsewhere.
    static func gap(inFrontOf layer: Layer) -> Double {
        layer == .venusDisk || layer == .dPlate ? joinedGap : layerGap
    }

    /// The gap left between the other layers, and under the first: what the 15.0 mm space
    /// [F2021-SI §6.2.2] leaves once the layers and the two joins are in, shared evenly.
    public static let layerGap: Double = {
        let filled = Layer.allCases.map(\.thickness).reduce(0, +)
        return (strapBack - stackBottom - filled - 2 * joinedGap) / Double(Layer.allCases.count - 1)
    }()

    /// Each layer's middle plane.
    public static func middle(of layer: Layer) -> Double {
        let behind = Layer.allCases.prefix(layer.rawValue)
        return stackBottom + layerGap + behind.map { $0.thickness + gap(inFrontOf: $0) }.reduce(0, +) + layer.thickness / 2
    }

    /// A gear's middle plane: its layer's between b1 and the Strap, or its layer on the Circular
    /// Plate.
    public static func middle(ofGear gear: String) -> Double {
        FrontGearing.gear(gear).group.isOnCircularPlate ? CircularPlateLayout.middle(ofGear: gear) : middle(of: layer(of: gear))
    }

    /// The arbors off the center, each with the depths it spans: the planets' and the nodes' first
    /// arbors stand in b1, in Spoke B's and C's bearings and in Spoke A's flat [F2021-SI Fig. S12],
    /// up to their top gear; Mercury's idler and pin gear turn in the Strap [F2021 Fig. 5d] and
    /// come through it (`mercuryArborEnd`), Venus's in the D-plate [F2021-SI §5.4], down to
    /// their gear or disk.
    public struct Arbor: Sendable, Equatable {
        public let name: String
        public let position: PlanePoint
        public let span: ClosedRange<Double>
    }

    public static let arborRadius = 0.6  // chosen: not published (step 7c)
    /// An arbor's radius: the nodes' fills Spoke B's bearing ("their arbor exactly matches the
    /// large bearing on Spoke B" [F2021-SI §6.2.7]) and Venus's long arbor Spoke C's hole, where
    /// 44 "must turn in the bearing on Spoke C" [F2021-SI p.36], each as wide as FJ2012 measured
    /// its hole (`GearSpec.b1.bearings`, step 32); r1's is Fragment D's, at its round section
    /// (`FragmentD`, step 36); the others `arborRadius`.
    public static func radius(ofArbor name: String) -> Double {
        switch name {
        case "Nodes": GearSpec.b1.bearings[0].diameter / 2
        case "Venus": GearSpec.b1.bearings[1].diameter / 2
        case "r1": FragmentD.roundDiameter / 2
        default: arborRadius
        }
    }
    /// Mercury's idler and pin gear turn "directly in the Strap" [F2021 Fig. 5d], and their
    /// arbors "do not need to be recessed below the level of the Strap because there is no
    /// mechanism directly in front of the Strap on the line of Spoke B" [F2021-SI §6.2.8]: each
    /// comes through a round hole in the Strap and ends a millimeter in front of it, as
    /// [F2021-SI Fig. S22h] shows ends on the Strap's front (how far isn't given). Until step 38
    /// they ended at the Strap's back face.
    public static let mercuryArborProud = 1.0  // chosen: not published (step 38)
    public static let mercuryArborEnd = strapBack + FrontLayout.strapThickness + mercuryArborProud
    /// The Strap's holes for them: the arbor and a little play.
    public static let strapBearing = arborRadius + 0.05  // play chosen (step 38)
    /// The arbors that turn in the Strap, where it has those holes.
    public static var strapBearings: [PlanePoint] { [mercuryIdler, mercuryPinGear] }

    /// Mercury's pipe, joining 72 and 89 round the fixed arbor (step 16b).
    public static let pipeRadius = arborRadius + 0.5  // chosen: not published (step 16b)

    static func top(_ layer: Layer) -> Double { middle(of: layer) + layer.thickness / 2 }
    static func bottom(_ layer: Layer) -> Double { middle(of: layer) - layer.thickness / 2 }

    /// Mercury's arbor is fixed: riveted through the floor of Spoke A's depressed flat, its end
    /// peened flush with b1's back (chosen), it carries the pipe 72 + 89 turn on [F2021-SI §6.2.8].
    /// The nodes' and Venus's turn in their bearings, through b1 to its back face (step 32).
    /// Venus's long arbor reaches up into its bracket's arm (`venusBracket`). r1's is Fragment D's:
    /// from the disk's back face through the D-plate to its domed tip in the Strap (`FragmentD`).
    public static let arbors: [Arbor] = [
        Arbor(name: "Mercury", position: mercuryArbor, span: -b1Front...top(.mercuryGears)),
        Arbor(name: "Nodes", position: nodesArbor, span: -b1Front...top(.nodesOutput)),
        Arbor(name: "Venus", position: venusArbor, span: -b1Front...top(.dPlate)),
        Arbor(name: "Mercury 40", position: mercuryIdler, span: bottom(.mercuryGears)...mercuryArborEnd),
        Arbor(name: "Mercury 20", position: mercuryPinGear, span: bottom(.mercuryDisk)...mercuryArborEnd),
        Arbor(name: "Venus 26", position: venusIdler, span: bottom(.venusGears)...top(.dPlate)),
        Arbor(name: "r1", position: venusPinGear, span: bottom(.venusDisk)...FragmentD.tipEnd),
    ]

    /// Mercury's pipe: from the bottom of 72 to the top of 89, on Mercury's arbor.
    public static let mercuryPipe = Arbor(name: "Mercury pipe", position: mercuryArbor,
                                          span: bottom(.fixedGears)...top(.mercuryGears))

    /// The arbor a gear turns on or with.
    public static func arbor(of gear: String) -> String? {
        switch gear {
        case "Mercury 72", "Mercury 89": "Mercury"
        case "Nodes 62", "Nodes 64": "Nodes"
        case "Venus 44", "Venus 34": "Venus"
        case "Mercury 40", "Mercury 20", "Venus 26", "r1": gear
        default: nil
        }
    }

    // MARK: The fixings on b1's spokes

    /// The bracket that holds the top of Venus's long arbor [F2021-SI §5.4]: riveted to Spoke C's
    /// raised flat, which "exactly matches" it [F2021-SI Fig. S12c], a post up from the flat's
    /// middle and an arm back along the spoke over 34 to the arbor, at the D-plate's depth (the
    /// D-plate, from r1 over Spoke D in to the idler, is clear of Spoke C). No paper gives its shape: the post and
    /// arm are chosen (step 16b).
    public struct Bracket: Sendable, Equatable {
        /// The post's middle on b1 unturned, and its side (a square).
        public let post: PlanePoint
        public let postSide: Double
        /// The post's span front to back: from the flat's top to the arm's bottom.
        public let postSpan: ClosedRange<Double>
        /// The arm along Spoke C, from its inner end round the arbor to its outer end over the
        /// post, distances from the center; its width; its span front to back.
        public let arm: ClosedRange<Double>
        public let armWidth: Double
        public let armSpan: ClosedRange<Double>
    }

    public static let venusBracket: Bracket = {
        let spokeC = flat(onSpoke: 2)
        // As wide as the arbor it holds and a millimeter of metal either side (step 32: the
        // arbor is 4.3 mm across, where it was 1.2 mm in a 3 mm bracket).
        let side = 2 * (radius(ofArbor: "Venus") + 1.0)  // chosen: not published (step 16b; step 32)
        let armSpan = bottom(.dPlate)...top(.dPlate)
        return Bracket(post: center.moved(spokeC.radius, clockwiseFromTwelve: spokeDirection(2)), postSide: side,
                       postSpan: (b1Front + spokeC.height)...armSpan.lowerBound,
                       arm: (GearSpec.b1.bearings[1].radius - side / 2)...(spokeC.radius + side / 2), armWidth: side,
                       armSpan: armSpan)  // chosen (step 16b)
    }()

    /// The central disk that joins b1's spokes, and the rivet holding each spoke to it, together
    /// 1.2 mm proud of b1's front [F2021-SI §6.2.2, Fig. S12]. On Fragment A's CT the disk is
    /// 15.5 ± 1.0 mm in radius, with one rivet hole 4.6 to 5.2 mm across in each spoke, 10.1 to
    /// 11.7 mm from the axis; [F2021-SI Fig. S12b–c] shows the same. Price has "a circular
    /// plate 18.2 mm in radius", the spokes fixed "by one large rivet each" [P1974 p.28]; the
    /// CT's size is drawn (owner, 2026-12-12; docs/research.md, "The fittings on the CT"). Its
    /// hole is b1's own (`centralBore`).
    public static let centralDiskRadius = 15.5  // measured on the CT (ours, step 46)
    public static var centralDiskHole: Double { b1BoreRadius }
    /// The disk alone is 1.1 ± 0.3 mm thick on the CT, so the rivets' heads take the last 0.1 mm
    /// of the 1.2 (until step 50 the disk was 0.8 mm, chosen).
    public static let centralDiskThickness = 1.1  // measured on the CT (ours, step 46): 1.1 ± 0.3
    public static let spokeRivetRadius = 2.4  // measured on the CT (ours, step 46): holes 4.6–5.2 across
    public static let spokeRivetDistance = 10.9  // measured on the CT (ours, step 46): the four holes' mean
    /// Each spoke's rivet, through the disk into the spoke, its head standing to `stackBottom`.
    public static let spokeRivets: [PlanePoint] = (0..<GearSpec.b1.spokes).map {
        center.moved(spokeRivetDistance, clockwiseFromTwelve: spokeDirection($0))
    }

    // MARK: Pins, disks and followers

    /// Each inferior planet's disk, riveted to its pin gear, and the pin on it at distance d from
    /// the gear's axis [F2021-SI Table S9]. Venus's disk is Fragment D's, 21.5 mm [F2021-SI p.36];
    /// Mercury's leaves the same margin, 1.5 mm, beyond its pin (chosen).
    public static func diskRadius(_ planet: Planet.Name) -> Double {
        planet == .venus ? 21.5 : Planet.Train.of(planet).pinDistance + 1.5  // [F2021-SI p.36]; Mercury's chosen (step 7c)
    }
    /// The pins on the pin gears and the slots they run in, as Freeth & Jones built theirs: "The
    /// pins are 1 mm in radius. The slots are taken as minimum length + 0.2 mm to allow for
    /// clearance" [FJ2012 §4.2.3, §4.2.4], so a slot reaches 0.1 mm past the pin's edge at each end
    /// of its travel. Until step 50 the pins were 0.5 mm, chosen.
    public static let pinRadius = 1.0  // [FJ2012 §4.2.3, §4.2.4]
    public static let slotEndClearance = 0.1  // [FJ2012 §4.2.3, §4.2.4]: 0.2 mm on the slot's length
    /// A slot whose pin's center runs over `travel`: the pin's radius and the clearance beyond each end.
    public static func slot(forTravel travel: ClosedRange<Double>) -> ClosedRange<Double> {
        let spare = pinRadius + slotEndClearance
        return (travel.lowerBound - spare)...(travel.upperBound + spare)
    }

    public static func diskLayer(_ planet: Planet.Name) -> Layer { planet == .venus ? .venusDisk : .mercuryDisk }
    public static func followerLayer(_ planet: Planet.Name) -> Layer { planet == .venus ? .venusFollower : .mercuryFollower }

    /// A follower: an arm from a hub on its tube, out past the pin's farthest reach, with a slot
    /// the pin slides in [F2021-SI §4.2.2].
    public struct Follower: Sendable, Equatable {
        public let hubRadius: Double
        public let length: Double
        public let width: Double
        public let slot: ClosedRange<Double>
        public let slotWidth: Double
    }

    /// The pin runs between i − d and i + d from the center; the slot is that travel's
    /// (`slot(forTravel:)`), the arm 2 mm beyond (chosen, step 7c).
    public static func follower(_ planet: Planet.Name) -> Follower {
        let train = Planet.Train.of(planet)
        let near = train.baseDistance - train.pinDistance, far = train.baseDistance + train.pinDistance
        return Follower(hubRadius: tubeRadius(planet == .venus ? .venus : .mercury) + 1.0, length: far + 2.0, width: 3.0,
                        slot: slot(forTravel: near...far), slotWidth: 2 * pinRadius + 0.2)  // width chosen (step 7c)
    }

    /// How far a follower swings either side of its pin gear's direction: the pin, d from the pin
    /// gear's axis at distance i, is never more than asin(d / i) off that direction.
    public static func followerSwing(_ planet: Planet.Name) -> Double {
        let train = Planet.Train.of(planet)
        return asin(train.pinDistance / train.baseDistance) * 180 / .pi
    }

    // MARK: The bar, the D-plate, the tubes

    /// The mean Sun's bar: from its hub on the mean Sun's tube across the fixed gears out to the
    /// block on Spoke D and 3 mm beyond, 4 mm wide (chosen).
    public static let barWidth = 4.0  // chosen: not published (step 7c)
    public static let barLength = meanSunBlockRadius + 3.0  // to the block, 3 mm beyond chosen (step 7c)

    /// The bar's end at the block (step 38). The bar "bridges the fixed gears", so it lies more
    /// than 4 mm above b1's face, while the block's hole, "pierced to accommodate a fixing pin",
    /// is 2.3 mm above it [F2021-SI §6.2.6, Fig. S12d]. The figures draw the bar's end coming
    /// down at the block with a pin across it [F2021 Fig. 5a; F2021-SI Fig. S22c]; how isn't
    /// said. Here the end is a fork: a cheek either side of the block, joined over its top, the
    /// pin through both cheeks and the block's hole, across the spoke. Every size is chosen.
    /// Until step 38 the flat bar crossed the block's top with no pin.
    public struct BarFork: Sendable, Equatable {
        /// Along Spoke D from the center: from a little before the block to the bar's end.
        public let along: ClosedRange<Double>
        /// Across the spoke, from its center line: the gap the block stands in, and the outside.
        public let innerHalfWidth: Double
        public let halfWidth: Double
        /// Front to back: the cheeks, and the piece that joins them over the block's top.
        public let cheekSpan: ClosedRange<Double>
        public let bridgeSpan: ClosedRange<Double>
    }

    public static let barFork: BarFork = {
        let inner = blockSize.depth / 2 + 0.05                    // chosen: the block and a little play (step 38)
        let barTop = top(.meanSunBar)
        return BarFork(along: (meanSunBlockRadius - blockSize.length / 2 - 1.0)...barLength,   // chosen: from 1 mm before the block (step 38)
                       innerHalfWidth: inner, halfWidth: inner + 1.0,            // chosen: cheeks 1 mm thick (step 38)
                       cheekSpan: (b1Front + 1.0)...barTop,                         // chosen: to 1 mm above the spoke (step 38)
                       bridgeSpan: (b1Front + blockSize.height + 0.1)...barTop)     // chosen: 0.1 mm over the block (step 38)
    }()

    /// The pin through the fork and the block's 1.4 mm hole, at the hole's height, a millimeter
    /// proud of each cheek (chosen, as the pillars' pins are).
    public static let barPinDiameter = 1.3  // chosen: not published (step 38)
    public static let barPinLength = 2 * (barFork.halfWidth + 1.0)  // chosen (step 38)
    public static let barPinMiddle = b1Front + blockHole.height     // [F2021-SI Fig. S12d]

    /// The D-plate, soldered under the Strap, carrying r1's and the idler 26's arbors: 1.0 mm
    /// thick and 25.3 mm wide [F2021-SI p.36, p.37]. Its outline is the 2021 reconstruction's
    /// [F2021-SI Fig. S14; F2021 Fig. 5c]: round about r1's arbor, 25.3 mm across, its sides
    /// running straight in to a small round lobe that holds the idler's bearing. The surviving
    /// part is "not symmetrical relative to the arbor" and the rest is reconstructed "as
    /// asymmetrical, so that the missing part can serve as ... a bearing for an idler gear 26"
    /// [F2021-SI §5.4]. The lobe's size isn't given (step 38; a rectangle along the Strap
    /// before). With r1 over Spoke D, the round end reaches past the Strap's edge.
    public static let dPlateRoundRadius = FrontLayout.strapWidth / 2  // "Width 25.3 mm" [F2021-SI p.36]
    public static let dPlateLobeRadius = 3.0                          // chosen: not published (step 38)
    /// The round hole in the lobe that the idler's arbor turns in: the arbor and a little play.
    public static let dPlateIdlerBearing = arborRadius + 0.05         // play chosen (step 38)

    /// The tubes on the central axis, each round the one inside it: the central arbor innermost
    /// (`BackLayout.centralArborRadius`), then the fixed tube that holds 51 and 49 (from the Main
    /// Plate, through b2 and b1, which turn on it, to the 49: "mounted on a tube through b1, fixed
    /// to the Main Plate" [F2021-SI §6.2.6]; Wright has b1 turning on such a pipe [FJ2012 §3.5]),
    /// then each output's from its gear or follower forwards: the mean Sun's (on to b0, in front
    /// of the fixed tube, the innermost of the nine), the nodes', Mercury's and Venus's [F2021-SI §6.2.3]. The
    /// Circular Plate's five go on outside Venus's (`CircularPlateLayout.Tube`). All are hollow
    /// (step 32).
    public enum Tube: Int, Sendable, CaseIterable {
        case fixed = 0, meanSun, nodes, mercury, venus

        /// Its place counted out from the arbor, for the nine output tubes' even spacing. The
        /// fixed tube stands behind them at its own measured width (`fixedPipeRadius`).
        var place: Int { max(1, rawValue) }
    }

    /// The outside of the whole output tube system, the Date tube's [F2021-SI §3.4]
    /// (`CircularPlateLayout.tubeRadius`).
    public static let tubeSystemRadius = 8.8  // [F2021-SI §3.4]
    /// The tubes' wall, as the outer tubes' and FJ2012's own model [FJ2012 §3.8]. From step 32
    /// to step 38 these four had 0.35 mm walls, to pass Venus's idler 26 where it then stood.
    public static let tubeWall = 0.5        // chosen (step 38), as FJ2012's own model [FJ2012 §3.8]
    /// The nine tubes round the central arbor: these four places and the Circular Plate's five.
    static let tubePlaces = 9
    /// From one tube's outside to the next: the nine spread evenly from the arbor to the Date
    /// tube's 8.8 mm, about 0.74 mm apart, so 0.24 mm clear between tubes (step 38).
    public static let tubeSpacing = (tubeSystemRadius - BackLayout.centralArborRadius) / Double(tubePlaces)

    /// A tube's outside: the arbor's, then an even step for each tube out to it. The fixed
    /// tube's is its own, measured (`fixedPipeRadius`).
    public static func tubeRadius(_ tube: Tube) -> Double {
        tube == .fixed ? fixedPipeRadius : BackLayout.centralArborRadius + tubeSpacing * Double(tube.place)
    }
    /// A tube's inside: what it is round passes through here. The fixed tube's is the mean
    /// Sun's, the innermost: the same play round the central arbor.
    public static func tubeBore(_ tube: Tube) -> Double { tubeRadius(tube == .fixed ? .meanSun : tube) - tubeWall }

    // MARK: The fixed tube's sizes (step 46)

    /// The fixed tube, a pipe standing on the Main Plate: "b1 turns on a bearing attached to a
    /// central pipe, fixed to the Main Plate, which ends in a squared boss" [FJ2012 §3,
    /// reporting Wright], "a stationary boss with a squared upper end" which "indicates that at
    /// least one fixed wheel was planted there" [W2005c p.2]. On Fragment A's CT it is round,
    /// 8.7 ± 0.3 mm across, from the Main Plate to 0.5 mm behind b1's middle plane, and from
    /// there forwards square, 6.0 ± 0.3 mm a side (the square filed from the round: its
    /// diagonal is 8.5), its sides square to the plate's edges; b1's own hole is 9.3 mm across
    /// and the arbor inside the pipe 4.2 (docs/research.md, "The fittings on the CT"). Price
    /// has the square as "a 6.3 mm square hole" in b1's hub [P1974 p.28]. In the fragment the
    /// square ends 0.8 mm in front of the hub; here it runs on to carry the fixed 51 and 49
    /// [F2021-SI §6.2.6], each on a square hole (owner, 2026-12-12).
    public static let fixedPipeRadius = 4.35      // measured on the CT (ours, step 46)
    public static let fixedPipeSquare = 6.0       // measured on the CT (ours, step 46); 6.3 [P1974 p.28]
    public static let b1BoreRadius = 4.65         // measured on the CT (ours, step 46)
    /// Where the pipe turns from round to square.
    public static let fixedPipeSquareStart = -0.5  // measured on the CT (ours, step 46)
    /// The gears planted on the pipe's square, each with a square hole.
    public static let onThePipesSquare: Set<String> = ["fixed gear 51", "fixed gear 49"]

    /// The hole through a gear on the central axis, for the tube it sits on or the one that
    /// passes through it (step 32): b1 and b2 turn on the fixed tube, b1 with the play the CT
    /// shows; the fixed 51 and 49 are planted on its square (`onThePipesSquare`), and the nodes' 48 carries its own tube, whose bore lets the mean Sun's
    /// through. b3 is fixed on the solid arbor and has none.
    public static func centralBore(of gear: String) -> Double? {
        switch gear {
        case "b1": b1BoreRadius
        case "b2": fixedPipeRadius
        // The circle their square hole lies in: the square's corners.
        case "fixed gear 51", "fixed gear 49": fixedPipeSquare / 2.0.squareRoot()
        case "Nodes output gear 48": tubeBore(.nodes)
        default: nil
        }
    }

    /// Where each tube starts, front to back: the fixed tube from the Main Plate's front face; each output's
    /// from its gear's, bar's or follower's middle. The fixed tube ends at the 49's front face.
    public static func tubeStart(_ tube: Tube) -> Double {
        switch tube {
        case .fixed: BackLayout.mainPlateFront  // [F2021-SI p.49] (step 22)
        case .meanSun: middle(of: .meanSunBar)
        case .nodes: middle(of: .nodesOutput)
        case .mercury: middle(of: .mercuryFollower)
        case .venus: middle(of: .venusFollower)
        }
    }

    public static let fixedTubeEnd = top(.nodesInput)

    /// The round hole in the D-plate that r1's arbor turns in, "whose hole is circular"
    /// [F2021-SI §5.4]: the arbor's round section and a little play (chosen).
    public static let dPlateBearing = FragmentD.roundDiameter / 2 + 0.05  // play chosen (step 36)

    /// The Strap's central hole, round the tubes it lets through.
    public static let strapHole = tubeRadius(.venus) + 0.3  // chosen (step 7c)
}
