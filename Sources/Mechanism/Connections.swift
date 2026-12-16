/// What drives each drawn part and what holds it (step 15, docs/features/connections.md): one
/// entry per part the scene draws, by the part's name (a gear by its label, "arbor e", "Mercury
/// follower", "Moon pointer"). Every part the App draws carries one of these names, and takes its
/// evidence class from here (`Evidence`).
///
/// Each entry says how the part moves (`Drive`: fixed, turned by hand, meshing with a gear,
/// fixed to a part it turns with, or turned by a pin in its slot) and which part holds it in
/// place (an arbor, stud, tube, plate or bracket). Following the drives from a part leads, gear
/// by gear, back to the crank's knob or to something fixed. The front trains are epicyclic: b1
/// carries each gear round the fixed gear it meshes with, so a front gear's chain ends at that
/// fixed gear, and what carries it round is found through its holders (the 72 on Mercury's
/// arbor, on b1). Step 17 follows both to show one train at a time. Following the holders leads
/// to the wooden case (step 23a), which holds everything else.
///
/// A part with no driver or no holder lists a `Gap`, naming what is missing and the step that
/// adds it, so no part arrives floating and the gaps can only shrink
/// (`ConnectionAuditTests`). A gap can also note a fixing that is incomplete though its holder is
/// drawn (a bracket or rivet not drawn).
///
/// The names are checked one way: a part is held "by" a named part, never by where it is.
/// Whether the two actually touch in 3D is the layout tests' business (`BackLayoutTests`,
/// `FrontGearLayoutTests`, `CircularPlateLayoutTests`, `FrontDialStackTests`).
public enum Connections {
    /// How a part is made to move.
    public enum Drive: Sendable, Equatable {
        /// It stands still.
        case fixed
        /// Turned or set by hand: the crank's knob, the calendar ring.
        case byHand
        /// A gear turned by the teeth of this gear.
        case meshesWith(String)
        /// Fixed to this part, so it turns with it: a gear on its arbor, a pointer on its tube.
        case turnsWith(String)
        /// Turned by this pin, which rides in its slot.
        case pinAndSlot(String)

        /// The part it takes its motion from, if any.
        public var source: String? {
            switch self {
            case .fixed, .byHand: nil
            case .meshesWith(let part), .turnsWith(let part), .pinAndSlot(let part): part
            }
        }

        /// How it reads in the audit: "meshes with a1".
        public var text: String {
            switch self {
            case .fixed: "fixed"
            case .byHand: "by hand"
            case .meshesWith(let part): "meshes with \(part)"
            case .turnsWith(let part): "turns with \(part)"
            case .pinAndSlot(let part): "pin and slot: \(part)"
            }
        }
    }

    /// A connection not drawn yet, and the step planned to draw it (docs/plan.md); no step when
    /// the owner decided to leave it undrawn, which `missing` then says with the decision's date.
    public struct Gap: Sendable, Equatable {
        public let missing: String
        public let step: Int?

        public init(_ missing: String, step: Int?) {
            self.missing = missing
            self.step = step
        }
    }

    /// One drawn part: its class, what drives it and what holds it; nil where nothing drawn does,
    /// which `gaps` then explains.
    public struct Connection: Sendable, Equatable {
        public let part: String
        public let evidence: Evidence
        public let drive: Drive?
        public let heldBy: String?
        public let gaps: [Gap]
        /// The short name an export's credit gives it, for a hypothetical part; nil for the rest
        /// (`HypotheticalGroup`, step 56).
        public let group: HypotheticalGroup?
    }

    // MARK: Names shared with the App

    /// The shaft on a back axis (`BackLayout.axes`).
    public static func shaft(_ axis: String) -> String { "arbor \(axis)" }

    /// An arbor off the center on b1's front or the Circular Plate (`FrontGearLayout.arbors`,
    /// `CircularPlateLayout.arbors`): "Mercury arbor", "gear 52 arbor"; a superior planet's stud and hub
    /// keep their own names ("Mars stud").
    public static func arbor(_ name: String) -> String {
        name.hasSuffix(" stud") || name.hasSuffix(" hub") ? name : "\(name) arbor"
    }

    /// A tube on the central axis.
    public static func tube(_ tube: FrontGearLayout.Tube) -> String {
        switch tube {
        case .fixed: "fixed tube"
        case .meanSun: "mean Sun output tube"
        case .nodes: "Nodes output tube"
        case .mercury: "Mercury output tube"
        case .venus: "Venus output tube"
        }
    }

    public static func tube(_ tube: CircularPlateLayout.Tube) -> String {
        switch tube {
        case .trueSun: "true Sun output tube"
        case .mars: "Mars output tube"
        case .jupiter: "Jupiter output tube"
        case .saturn: "Saturn output tube"
        case .date: "Date output tube"
        }
    }

    /// A back dial's pointer: "Games pointer", "Metonic pointer".
    public static func pointer(_ dial: String) -> String { "\(dial.prefix(1).uppercased())\(dial.dropFirst()) pointer" }
    /// A back dial's engraved scale: "Saros Scale", "Callippic Scale" (one part a dial, step 80a).
    public static func scale(_ dial: String) -> String { "\(dial.prefix(1).uppercased())\(dial.dropFirst()) Scale" }
    /// What carries a spiral pointer (`SpiralPointerFixing`), by the paper's names [ASCE2014 §2.1].
    public static func pointerArbor(_ dial: String) -> String { "\(pointer(dial)) arbor" }
    public static func pointerHeadCap(_ dial: String) -> String { "\(pointer(dial)) head cap" }
    public static func pointerBracket(_ dial: String) -> String { "\(pointer(dial)) bracket" }
    public static func pointerBracketPin(_ dial: String) -> String { "\(pointer(dial)) bracket pin" }

    /// A planet's parts: "Mars pin", "Venus disk", "Saturn ring".
    public static func planetPart(_ planet: Planet.Name, _ part: String) -> String { "\(planet.title) \(part)" }
    /// Fragment D's cross pin and rivets (`FragmentD`, step 36).
    public static let r1ArborPin = "r1 arbor pin"
    /// The pin that fixes the mean Sun's bar to Spoke D's block (step 38).
    public static let barPin = "mean Sun bar pin"
    /// The bar's forked end astride Spoke D's block: one piece with the bar, named apart since
    /// it stands as deep as the block, across every layer between b1 and the bar (step 44).
    public static let barFork = "mean Sun bar fork"
    public static let venusDiskRivet = "Venus disk rivet"
    public static let dPlateLetters = "D-plate letters"
    /// A Parapegma Plate's rivet: the lower plate's survives, in Fragment 20 (step 45).
    public static func parapegmaRivet(lowerPlate: Bool) -> String { lowerPlate ? "Parapegma rivet, lower plate" : "Parapegma rivet" }
    /// The reconstructed half of the Dial Plate's sink floor, with the holes no fragment keeps:
    /// part of the plate itself, named apart only so the evidence view can tell it from the
    /// surviving half. Guide mode's spotlight keeps it the plate's color (`GuideCard.spotlit`).
    public static let reconstructedSinkFloor = "Dial Plate holes, reconstructed"

    /// The engraved markings: scale lines, glyphs and letters cut into the part that holds them,
    /// with no body of their own. Guide mode's spotlight fades one that isn't its card's into
    /// its holder (`GuideCard.spotlit`); a solid part fixed to a plate (the Front Cover's
    /// molding, the Sub-Plate's bar) is not one, and is dimmed. An explicit list, since the
    /// evidence classes don't tell a ring from its scale; `SpotlightTests` holds it to what the
    /// scene draws as engraving, both ways.
    public static let markings: Set<String> = {
        var names: Set<String> = ["eclipse limits", "Age of the Moon scale", dPlateLetters, "Saros fiducial marks, reconstructed"]
        for name in ["Zodiac Scale", "Egyptian Calendar Scale", "eclipse glyphs", "back dial inscriptions"] {
            names.formUnion([name, "\(name), reconstructed"])
        }
        // Each inscription, and its restored letters, drawn by the looks that restore them.
        for plate in ["Parapegma", "Back Plate", "Back Cover", "Front Cover"] {
            names.formUnion(["\(plate) Inscription", "\(plate) Inscription, restored"])
        }
        names.formUnion(["metonic", "saros", "games", "exeligmos", "callippic"].map(scale))
        names.formUnion(Planet.Name.allCases.map { planetPart($0, "synodic scale") })
        return names
    }()

    /// The retaining pin through a pillar's pierced end (step 36).
    public static func pillarPin(long: Bool) -> String { "\(long ? "long" : "short") pillar pin" }

    // MARK: The table

    /// Every drawn part's connection with these options: which parts are drawn changes with them
    /// (the Dragon Hand's train, the lunar-day pointer, b0 and q1), and so does what drives the
    /// phase sphere and what Mercury's tube turns on. Every part is listed whether drawn or not.
    public static func all(_ options: ReconstructionOptions = .standard) -> [Connection] {
        var list: [Connection] = []
        func add(_ part: String, _ evidence: Evidence, _ drive: Drive?, _ heldBy: String?, _ gaps: [Gap], group: HypotheticalGroup?) {
            list.append(Connection(part: part, evidence: evidence, drive: drive, heldBy: heldBy, gaps: gaps,
                                   group: evidence == .hypothetical ? group : nil))
        }
        func gear(_ label: String, _ drive: Drive?, _ heldBy: String?, _ gaps: [Gap] = [], group: HypotheticalGroup? = nil) {
            add(label, Evidence.gear(label), drive, heldBy, gaps, group: group ?? HypotheticalGroup.ofGear(label))
        }
        func part(_ name: String, _ kind: Evidence.Part, _ drive: Drive?, _ heldBy: String?, _ gaps: [Gap] = []) {
            add(name, Evidence.part(kind), drive, heldBy, gaps, group: HypotheticalGroup.of(kind, named: name))
        }
        // The wooden case holds the plates (`Case`, step 23a): no source shows metal joining them
        // (owner, 2026-12-08, step 22). It is the one part that holds itself: every chain of
        // holders ends at it, or at a gap.
        part("case", .caseWood, .fixed, nil)
        part("Main Plate batten", .batten, .fixed, "case")
        // The strip round the box's inside that the back plate sits against, part of the box:
        // named apart so the exploded view can take it out with the back plate (step 44).
        part("Back Plate ledge", .caseWood, .fixed, "case")
        part("Parapegma rail", .parapegmaRail, .fixed, "case")
        // The rivets: Fragment 20's, through the lower plate, named apart from the upper plate's,
        // taken the same [IAM2016 §3.9] (step 45).
        part(parapegmaRivet(lowerPlate: true), .parapegmaRivet, .fixed, "Parapegma rail")
        part(parapegmaRivet(lowerPlate: false), .lostParapegmaRivet, .fixed, "Parapegma rail")
        // The catches: the surviving ones named apart from those taken the same (`Case.catchName`).
        part("Dial Plate catch, lower left", .dialPlateCatch, .fixed, "Parapegma catch bearing")
        part("Dial Plate catch", .lostCatch, .fixed, "Parapegma catch bearing")
        part("Parapegma catch bearing, upper right", .dialPlateCatch, .fixed, "Parapegma Plate")
        part("Parapegma catch bearing", .lostCatch, .fixed, "Parapegma Plate")
        part("Parapegma Inscription", .parapegmaPlate, .fixed, "Parapegma Plate")
        // Each inscription's restored letters, drawn by the evidence view only (step 27e).
        part("Parapegma Inscription, restored", .restoredText, .fixed, "Parapegma Plate")
        part("Back Plate Inscription, restored", .restoredText, .fixed, "Back Plate")
        part("Back Cover Inscription, restored", .restoredText, .fixed, "Back Cover")
        part("Front Cover Inscription, restored", .restoredText, .fixed, "Front Cover")
        // The covers (step 23b): the Back Cover held by its catches, whose bolts run into slots
        // in the case's walls; the Front Cover in its molding, standing on the Dial Plate.
        part("Back Cover", .backCover, .fixed, "Back Cover catch")
        part("Back Cover Inscription", .backCover, .fixed, "Back Cover")
        part("Back Cover catch, bottom right", .backCoverCatch, .fixed, "case")
        part("Back Cover catch", .lostCatch, .fixed, "case")
        part("Front Cover", .frontCover, .fixed, "Front Cover molding")
        part("Front Cover molding", .frontCoverMolding, .fixed, "Dial Plate")
        part("Front Cover Inscription", .frontCover, .fixed, "Front Cover")

        // The back: each arbor's first gear is driven by a mesh, the rest turn with it; each
        // gear on its axis's shaft but e4, one piece with e3 [J2017 p.219] (step 33), and b1 and b2,
        // which turn on the fixed tube round the central arbor [F2021-SI §6.2.6] (step 32).
        let backDrivers = Dictionary(uniqueKeysWithValues: BackLayout.meshes.map { ($0.driven, $0.driver) })
        for arbor in BackGearing.all {
            let gears = arbor.labels
            for (index, label) in gears.enumerated() {
                let drive: Drive = index > 0 ? .turnsWith(gears[0]) : label == "b1" ? .meshesWith("a1") : .meshesWith(backDrivers[label]!)
                let axis = BackLayout.axisName(of: label)
                gear(label, drive, label == "e4" ? "e3" : axis == "b" ? tube(.fixed) : shaft(axis))
            }
        }
        // The Moon's uneven train on the e3/e4 table (`LunarTable`): k1 turned by e5, k2 by the
        // pin on k1, then back through e6 and e1 to b3, fixed on the central arbor.
        gear("k1", .meshesWith("e5"), LunarTable.stud)
        gear("k2", .pinAndSlot("k1 pin"), LunarTable.stud)
        gear("e6", .meshesWith("k2"), shaft("e"))
        gear("e1", .turnsWith("e6"), shaft("e"))
        gear("b3", .meshesWith("e1"), "central arbor")
        part("k1 pin", .lunarPin, .turnsWith("k1"), "k1")
        // One stepped stud planted in e3 carries both [W2005b p.61]; the piece that closed
        // k2's slot at the rim, with its tooth, is lost (step 46).
        part(LunarTable.stud, .lunarTableStud, .turnsWith("e3"), "e3")
        part(LunarTable.closingPiece, .lostSlotPiece, .turnsWith("k2"), "k2")
        // A block on e3's back beside k1, with its peg, seen on the CT; what it held is not known (step 47).
        part(LunarTable.block, .lunarTableBlock, .turnsWith("e3"), "e3")
        part(LunarTable.blockPeg, .lunarTableBlock, .turnsWith("e3"), LunarTable.block)
        part("k2 bridge", .lunarTableFixing, .turnsWith("k2 bridge lug"), "k2 bridge lug")
        part("k2 bridge lug", .lunarTableFixing, .turnsWith("e4"), "e4")
        // A shaft turns with the first arbor on its axis, in its bearing in the Main Plate, or for
        // f in the back plate (`BackLayout.shaft`, step 22). Axis b's is the central arbor, listed
        // with the front's parts: it turns with b3, not b1 (step 32).
        for axis in BackLayout.backShaftAxes {
            let first = BackGearing.all.first { BackLayout.axisName(of: $0.labels[0]) == axis.name }!
            // An arbor with only hypothetical gears on it (p's and the Callippic dial's) is
            // hypothetical with them (step 45).
            let gears = BackGearing.all.filter { BackLayout.axisName(of: $0.labels[0]) == axis.name }.flatMap(\.labels)
            let kind: Evidence.Part = gears.allSatisfy { Evidence.gear($0) == .hypothetical } ? .callippicArbor : .backArbor
            part(shaft(axis.name), kind, .turnsWith(first.labels[0]),
                 BackLayout.heldByBackPlate.contains(axis.name) ? "Back Plate" : "Main Plate")
        }
        // The frame (`Frame`, step 22): the Main Plate, b1's brackets and the spacers b1 slides
        // on, riveted or soldered to it, and the spacer under d2.
        part("Main Plate", .mainPlate, .fixed, "Main Plate batten")
        part("b1 bracket", .frameFitting, .fixed, "Main Plate")
        part("b1 spacer", .frameFitting, .fixed, "Main Plate")
        part("d2 spacer", .frameFitting, .fixed, "Main Plate")
        // Over d1, a bridge on two supports keeps it on its arbor; its top is lost (step 47).
        part(BridgeOverD1.support, .d1BridgeSupport, .fixed, "Main Plate")
        part(BridgeOverD1.top, .lostD1Bridge, .fixed, BridgeOverD1.support)
        part("Back Plate", .backPlate, .fixed, "case")
        // Each back dial's scale, one part a dial since step 80a, so the guide lights one alone.
        for dial in ["metonic", "saros", "games", "exeligmos"] { part(scale(dial), .backMarkings, .fixed, "Back Plate") }
        part("eclipse glyphs", .backMarkings, .fixed, "Back Plate")
        part("back dial inscriptions", .backMarkings, .fixed, "Back Plate")
        // The dials' markings lost on the fragments, drawn apart (step 27f).
        part("eclipse glyphs, reconstructed", .lostMarkings, .fixed, "Back Plate")
        part("back dial inscriptions, reconstructed", .lostMarkings, .fixed, "Back Plate")
        // Three of the Saros dial's four fiducial marks are presumed; the fourth, read on the
        // fragment, is drawn with the scales [J2020 §2] (step 37).
        part("Saros fiducial marks, reconstructed", .lostMarkings, .fixed, "Back Plate")
        part("Back Plate Inscription", .backMarkings, .fixed, "Back Plate")
        part(scale("callippic"), .callippicScale, .fixed, "Back Plate")
        for dial in BackDialLayout.subsidiaryDials {
            let kind: Evidence.Part = dial.isHypothetical ? .callippicPointer : dial == BackDialLayout.exeligmos ? .exeligmosPointer : .smallPointer
            part(pointer(dial.name), kind, .turnsWith(shaft(dial.axis)), shaft(dial.axis))
        }
        // A spiral pointer slides through its bracket; a pin fastens the bracket to the head cap,
        // which sits on the square tip of the arbor that comes out through the plate
        // [ASCE2014 §2.1] (`SpiralPointerFixing`, step 35). The Metonic pointer's survive in
        // Fragment B, but its pin; the Saros pointer's are lost.
        for (spiral, kind, fixing) in [(BackDialLayout.metonic, Evidence.Part.metonicPointer, Evidence.Part.metonicPointerFixing),
                                       (BackDialLayout.saros, .sarosPointer, .lostPointerFixing)] {
            let arbor = pointerArbor(spiral.name), cap = pointerHeadCap(spiral.name)
            let bracket = pointerBracket(spiral.name), pin = pointerBracketPin(spiral.name)
            part(arbor, fixing, .turnsWith(shaft(spiral.axis)), "Back Plate")
            part(cap, fixing, .turnsWith(arbor), arbor)
            part(pin, .lostPointerFixing, .turnsWith(cap), cap)
            part(bracket, fixing, .turnsWith(pin), cap)
            part(pointer(spiral.name), kind, .turnsWith(bracket), bracket)
        }

        // The crank: the knob turned by hand turns the axle and a1, which turns b1; the axle turns
        // in a hole in the case's right wall (step 23a).
        part("crank knob", .crankKnob, .byHand, "crank axle")
        part("crank axle", .crankAxle, .turnsWith("crank knob"), "case")
        gear("a1", .turnsWith("crank axle"), "crank axle")

        // On b1's front: what b1 carries round, and the fixed tube the trains start from.
        part("fixed tube", .fixedTube, .fixed, "Main Plate")
        part("long pillar", .pillar, .turnsWith("b1"), "b1")
        part("short pillar", .pillar, .turnsWith("b1"), "b1")
        // Each plate is held down on its pillars' shoulders by a pin through each pillar's
        // pierced end [F2021-SI §5.2] (step 36).
        part(pillarPin(long: true), .pillarPin, .turnsWith("long pillar"), "long pillar")
        part(pillarPin(long: false), .pillarPin, .turnsWith("short pillar"), "short pillar")
        part("Strap", .strap, .turnsWith("short pillar"), "short pillar")
        part("D-plate", .fragmentD, .turnsWith("Strap"), "Strap")
        part(dPlateLetters, .fragmentD, .turnsWith("D-plate"), "D-plate")
        part("Circular Plate", .circularPlate, .turnsWith("long pillar"), "long pillar")
        part("pierced block", .spokeDBlock, .turnsWith("b1"), "b1")
        // b1's spokes are joined by a central disk, each riveted to it; Spoke C's raised flat
        // carries the bracket for Venus's long arbor (step 16b).
        part("central disk", .spokeFixing, .turnsWith("b1"), "b1")
        part("spoke rivet", .spokeFixing, .turnsWith("central disk"), "central disk")
        part("raised flat area", .spokeFixing, .turnsWith("b1"), "b1")
        part("Spoke C bearing ring", .spokeFixing, .turnsWith("b1"), "b1")
        part("Venus bracket", .frontGearing, .turnsWith("raised flat area"), "raised flat area")
        part("mean Sun bar", .frontGearing, .turnsWith("pierced block"), "pierced block")
        // The bar's forked end is pinned through the block's hole [F2021-SI §6.2.6] (step 38).
        part(barPin, .blockPin, .turnsWith("pierced block"), "pierced block")
        part(barFork, .frontGearing, .turnsWith("mean Sun bar"), "mean Sun bar")
        part("central arbor", .centralArbor, .turnsWith("b3"), tube(.fixed))
        part(tube(.meanSun), .frontGearing, .turnsWith("mean Sun bar"), "central arbor")
        part(tube(.nodes), .frontGearing, .turnsWith("Nodes output gear 48"), tube(.meanSun))
        part(tube(.mercury), .frontGearing, .turnsWith(planetPart(.mercury, "follower")), tube(options.dragonHand ? .nodes : .meanSun))
        part(tube(.venus), .frontGearing, .turnsWith(planetPart(.venus, "follower")), tube(.mercury))

        // The front gearing (`FrontGearing`): a fixed gear stands on its tube or plate; a driven
        // gear meshes; a gear sharing an arbor with a driven one turns with it.
        let frontDrivers = Dictionary(uniqueKeysWithValues: FrontGearing.meshes.map { ($0.driven, $0.driver) })
        let superior = Dictionary(uniqueKeysWithValues: FrontGearing.superiorPlanets.map { ($0, FrontGearing.superiorTrain($0)) })
        // The first gear on an arbor that a mesh drives: the rest of the arbor turns with it.
        func firstDriven(on arbor: String) -> String {
            FrontGearing.gears.map(\.spec.label).first { FrontGearLayout.arbor(of: $0) == arbor && frontDrivers[$0] != nil }!
        }
        func holder(of label: String) -> String {
            // Mercury's 72 + 89 turn on their pipe, round the fixed arbor [F2021-SI §6.2.8].
            if let name = FrontGearLayout.arbor(of: label) { return name == "Mercury" ? "Mercury pipe" : Connections.arbor(name) }
            switch label {
            case "fixed gear 51", "fixed gear 49": return tube(.fixed)
            case "fixed gear 56": return "Sub-Plate"
            case "Nodes output gear 48": return tube(.nodes)
            case "b0": return tube(.meanSun)
            case "gear 52", "gear 64", "true Sun 56": return Connections.arbor(label)
            default: break
            }
            for (planet, t) in superior {
                let onHub = CircularPlateLayout.pinGearIsOnHub(planet)
                switch label {
                case t.third: return Connections.arbor(t.second)
                case t.idler: return Connections.arbor(t.idler)
                case t.pinGear: return planetPart(planet, onHub ? "hub" : "stud")
                case t.slotGear: return planetPart(planet, onHub ? "stud" : "hub")
                case t.output: return planetPart(planet, "output tube")
                default: continue
                }
            }
            preconditionFailure("Connections: no holder for \(label)")
        }
        func coaxialDriver(of label: String) -> String {
            if let arbor = FrontGearLayout.arbor(of: label) { return arbor == "Mercury" ? "Mercury pipe" : firstDriven(on: arbor) }
            if label == "b0" { return tube(.meanSun) }
            for t in superior.values where label == t.third { return t.second }
            preconditionFailure("Connections: nothing drives \(label)")
        }
        for frontGear in FrontGearing.gears {
            let label = frontGear.spec.label
            let drive: Drive = if FrontGearing.fixedGears.contains(label) {
                .fixed
            } else if let driver = frontDrivers[label] {
                .meshesWith(driver)
            } else if let t = superior.values.first(where: { $0.slotGear == label }) {
                .pinAndSlot(planetPart(t.planet, "pin"))
            } else {
                .turnsWith(coaxialDriver(of: label))
            }
            gear(label, drive, holder(of: label))
        }
        // The arbors on b1: the nodes' turns with its gears in Spoke B's bearing, Venus's in Spoke
        // C's and its bracket; Mercury's is fixed, riveted to Spoke A, and its gears' pipe turns on
        // it [F2021-SI §5.4, §6.2.8]. The idlers' and pin gears' arbors turn in the Strap and the
        // D-plate (`FrontGearLayout.arbors`).
        for arbor in FrontGearLayout.arbors {
            let name = Connections.arbor(arbor.name)
            switch arbor.name {
            case "Mercury": part(name, .frontGearing, .turnsWith("b1"), "b1")
            case "Nodes": part(name, .frontGearing, .turnsWith(firstDriven(on: arbor.name)), "b1")
            case "Venus": part(name, .frontGearing, .turnsWith(firstDriven(on: arbor.name)), "Venus bracket")
            // Fragment D's arbor survives, with r1 and the disk squared onto it; it turns in the
            // D-plate, which its cross pin holds on [F2021-SI §5.4] (step 36).
            case "r1": part(name, .fragmentD, .turnsWith("r1"), "D-plate")
            default:
                part(name, .frontGearing, .turnsWith(firstDriven(on: arbor.name)), arbor.name == "Venus 26" ? "D-plate" : "Strap")
            }
        }
        part(r1ArborPin, .fragmentDPin, .turnsWith(Connections.arbor("r1")), Connections.arbor("r1"))
        part(venusDiskRivet, .fragmentD, .turnsWith("r1"), "r1")
        part("Mercury pipe", .frontGearing, .turnsWith(firstDriven(on: "Mercury")), Connections.arbor("Mercury"))
        // Mercury's and Venus's pin-and-slot: a disk riveted to the pin gear carries the pin; the
        // follower tracks it and turns the planet's tube (`FrontGearLayout.follower`).
        for planet in [Planet.Name.mercury, .venus] {
            let pinGear = FrontGearing.pinGear(planet)!
            part(planetPart(planet, "disk"), planet == .venus ? .fragmentD : .frontGearing, .turnsWith(pinGear), pinGear)
            part(planetPart(planet, "pin"), .frontGearing, .turnsWith(planetPart(planet, "disk")), planetPart(planet, "disk"))
            part(planetPart(planet, "follower"), .frontGearing, .pinAndSlot(planetPart(planet, "pin")), planetPart(planet, "output tube"))
        }

        // The Circular Plate (`CircularPlateLayout`): the fixed 56 on its sub-plate, held by a bar
        // riveted to the Front Plate's back; the arbors and studs on the plate; the true Sun's
        // crank, pin and follower; the superior planets' pins; the tubes, each turning on the one
        // inside it.
        part("Sub-Plate", .frontGearing, .fixed, "Sub-Plate bar")
        part("Sub-Plate bar", .frontGearing, .fixed, "Dial Plate")
        part("Sub-Plate bar rivet", .frontGearing, .fixed, "Sub-Plate bar")
        part("fixed gear 56 rivet", .frontGearing, .fixed, "fixed gear 56")
        for arbor in CircularPlateLayout.arbors {
            let name = Connections.arbor(arbor.name)
            if ["gear 52", "gear 64", "true Sun 56"].contains(arbor.name) {
                part(name, .frontGearing, .turnsWith(arbor.name), "Circular Plate")
            } else if arbor.name.hasSuffix(" stud") {
                // The offset stud stands on its hub (`CircularPlateLayout.arbors`).
                part(name, .frontGearing, .turnsWith("Circular Plate"), arbor.name.replacing(" stud", with: " hub"))
                // The pin across the stud's end, which keeps its gear on (step 46).
                part("\(name) pin", .frontGearing, .turnsWith(name), name)
            } else {
                part(name, .frontGearing, .turnsWith("Circular Plate"), "Circular Plate")
            }
        }
        part("true Sun pin arm", .frontGearing, .turnsWith(arbor("true Sun 56")), arbor("true Sun 56"))
        part("true Sun pin", .frontGearing, .turnsWith("true Sun pin arm"), "true Sun pin arm")
        part("true Sun follower", .frontGearing, .pinAndSlot("true Sun pin"), tube(.trueSun))
        for planet in FrontGearing.superiorPlanets {
            let pinGear = FrontGearing.superiorTrain(planet).pinGear
            part(planetPart(planet, "pin"), .frontGearing, .turnsWith(pinGear), pinGear)
        }
        let insideOf: [CircularPlateLayout.Tube: String] = [.trueSun: tube(.venus), .mars: tube(.trueSun), .jupiter: tube(.mars),
                                                            .saturn: tube(.jupiter)]
        part(tube(.trueSun), .frontGearing, .turnsWith("true Sun follower"), insideOf[.trueSun]!)
        let planetTubes: [Planet.Name: CircularPlateLayout.Tube] = [.mars: .mars, .jupiter: .jupiter, .saturn: .saturn]
        for planet in FrontGearing.superiorPlanets {
            let t = planetTubes[planet]!
            part(tube(t), .frontGearing, .turnsWith(FrontGearing.superiorTrain(planet).output), insideOf[t]!)
        }
        part(tube(.date), .dateTube, .turnsWith("Circular Plate"), "Circular Plate")

        // The front dial (`FrontDial`): the Dial Plate and its scales, the calendar ring in its
        // sink, the discs on their tubes and what rests on them, the central pointers.
        part("Dial Plate", .dialPlate, .fixed, "Dial Plate catch")
        part("Zodiac Scale", .dialPlate, .fixed, "Dial Plate")
        part("Zodiac Scale, reconstructed", .lostMarkings, .fixed, "Dial Plate")
        part("Dial Plate holes, reconstructed", .lostMarkings, .fixed, "Dial Plate")
        part("Parapegma Plate", .parapegmaPlate, .fixed, "Parapegma rivet")
        part("Egyptian calendar ring", .calendarRing, .byHand, "Dial Plate")
        part("Egyptian Calendar Scale", .calendarRing, .turnsWith("Egyptian calendar ring"), "Egyptian calendar ring")
        part("Egyptian Calendar Scale, reconstructed", .lostMarkings, .turnsWith("Egyptian calendar ring"), "Egyptian calendar ring")
        part("Egyptian calendar ring pin", .calendarRingPeg, .turnsWith("Egyptian calendar ring"), "Egyptian calendar ring")
        part("Date ring", .datePointer, .turnsWith(tube(.date)), tube(.date))
        part("Date pointer", .datePointer, .turnsWith("Date ring"), "Date ring")
        part("true Sun ring", .trueSun, .turnsWith(tube(.trueSun)), tube(.trueSun))
        part("true Sun pointer", .trueSun, .turnsWith("true Sun ring"), "true Sun ring")
        part("little golden sphere", .trueSun, .turnsWith("true Sun pointer"), "true Sun pointer")
        part(sunRays, .trueSun, .turnsWith("true Sun pointer"), "true Sun pointer")
        part("eclipse limits", .trueSun, .turnsWith("true Sun ring"), "true Sun ring")
        part("Age of the Moon scale", .trueSun, .turnsWith("true Sun ring"), "true Sun ring")
        for planet in Planet.Name.allCases {
            let planetTube = planet == .mercury ? tube(.mercury) : planet == .venus ? tube(.venus) : planetPart(planet, "output tube")
            part(planetPart(planet, "ring"), .planetRing, .turnsWith(planetTube), planetTube)
            part(planetPart(planet, "stone"), .planetRing, .turnsWith(planetPart(planet, "ring")), planetPart(planet, "ring"))
            part(planetPart(planet, "synodic scale"), .planetRing, .turnsWith(planetPart(planet, "ring")), planetPart(planet, "ring"))
            if FrontDialLayout.hasOppositionStone(planet) {
                part(planetPart(planet, "opposition stone"), .planetRing, .turnsWith(planetPart(planet, "ring")), planetPart(planet, "ring"))
            }
        }
        part("Dragon Hand", .dragonHand, .turnsWith(tube(.nodes)), tube(.nodes))
        // The Moon phase cylinder of Fragment C on the central arbor's squared end, the Moon
        // pointer fixed to its rim (step 40). The phase device (step 16a) is in it: b0 on the mean
        // Sun's tube turns q1 in the disc's rectangular hole, on the arbor along the pointer's
        // radius that turns the phase sphere (the 2021 differential, `FrontGearing`). Under
        // Carman & Di Cocco's gearing (`MoonPhaseAnomaly`, step 43) b0 isn't drawn: an input
        // gear on the same tube turns the pin gear, whose pin turns the slot gear over it, which
        // meshes q1, turned round, from the sphere's side. The two turn on a stud fixed to the
        // cylinder, on a bridge across the cheeks where the drum has them.
        part("Moon phase cylinder", .moonCylinder, .turnsWith("central arbor"), "central arbor")
        part("Moon phase cylinder spacer", .moonCylinderSpacer, .turnsWith("Moon phase cylinder"), "Moon phase cylinder")
        part("Moon pointer", .moonPointer, .turnsWith("Moon phase cylinder"), "Moon phase cylinder")
        part("Earth's dome", .earthDome, .turnsWith("Moon phase cylinder"), "Moon phase cylinder")
        // The sphere's arbor is the reconstructed one behind the disc, or the 2021 pictures' rod
        // across the front, which nothing in the fragment supports: a part of its own, with its
        // own class (step 41).
        let rod = options.moonCylinder == .rodOnFront
        let arbor = rod ? phaseRod : "Moon phase sphere arbor", arborClass: Evidence.Part = rod ? .phaseRod : .moonPointer
        typealias A = MoonPhaseAnomaly
        let differential = options.moonPhase == .differential
        gear("q1", .meshesWith(differential ? "b0" : A.slotGear), arbor)
        part(arbor, arborClass, .turnsWith("q1"), "Moon phase cylinder")
        if !differential {
            gear(A.inputGear, .turnsWith(tube(.meanSun)), tube(.meanSun), group: .phaseGears)
            gear(A.pinGear, .meshesWith(A.inputGear), A.stud, group: .phaseGears)
            part(A.pin, .phaseAnomaly, .turnsWith(A.pinGear), A.pinGear)
            gear(A.slotGear, .pinAndSlot(A.pin), A.stud, group: .phaseGears)
            part(A.stud, .phaseAnomaly, .turnsWith("Moon phase cylinder"), rod ? "Moon phase cylinder" : A.bridge)
            if !rod { part(A.bridge, .phaseAnomaly, .turnsWith("Moon phase cylinder"), "Moon phase cylinder") }
        }
        part("Moon phase sphere", .moonPointer, .turnsWith(arbor), arbor)
        // The lunar-day pointer's hub rides on the outermost tube passing up through it: the
        // nodes' on to the Dragon Hand when that is fitted, else the mean Sun's on to b0 or Carman &
        // Di Cocco's input gear. Its
        // train from b1 is left undrawn (`FrontDial`).
        part("lunar-day pointer", .lunarDayPointer, nil, tube(options.dragonHand ? .nodes : .meanSun),
             [Gap("its train from b1 [BTDR2020 part 2] (left undrawn, owner, 2026-12-07)", step: nil)])
        return list
    }

    /// Each part's class, by name; nil for a name not in the table.
    public static func evidence(of part: String) -> Evidence? { classes[part]?.evidence }

    /// A hypothetical part's group for the export credit, by name; nil for a part that isn't
    /// hypothetical, or a name not in the table.
    public static func group(of part: String) -> HypotheticalGroup? { classes[part]?.group }

    /// The rod across the Moon phase cylinder's front (`ReconstructionOptions.MoonCylinder`).
    public static let phaseRod = "Moon phase sphere rod"
    /// The ring of rays round the little golden sphere [F2021-SI p.9; F2021 Fig. 7] (step 42).
    public static let sunRays = "Sun's rays"

    /// From the defaults and the settings that draw parts of other names: the sphere's arbor
    /// behind the disc, and Carman & Di Cocco's phase gears, with their bridge on the cheeks there.
    private static let classes: [String: (evidence: Evidence, group: HypotheticalGroup?)] = Dictionary(
        (all() + all(ReconstructionOptions(moonCylinder: .arborBehind))
            + all(ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio),
                                        moonCylinder: .arborBehind)))
            .map { ($0.part, ($0.evidence, $0.group)) }, uniquingKeysWith: { first, _ in first })
}
