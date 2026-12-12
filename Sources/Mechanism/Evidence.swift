/// How well a part of the reconstruction is attested, in the 2021 authors' three grades: "Some
/// elements of our model are forced by the evidence; some are strongly indicated; and some are
/// hypothetical additions" [F2021-SI §1.2]. Here three classes:
///
/// - `survives`: some of the part is in the fragments. A part counts if any piece of it survives:
///   the back plate is drawn whole, though only pieces of it are in Fragments A, B, E and F.
/// - `reconstructed`: lost, but the 2021 model has it and it isn't a hypothetical addition: the
///   gears the surviving trains need ("forced by the data" [F2021-SI §1.2]), and the plain parts
///   any working machine needs (arbors, hubs, the small dials' pointers). A part whose survival no
///   source here confirms is put here, never under `survives`.
/// - `hypothetical`: no physical evidence (CLAUDE.md, "Code style for this project"): the planet
///   trains and the true Sun's, the Dragon Hand, the Callippic gearing, the knob, and the
///   front's fixings this project added (step 8e). The parts the app has drawn pale since Part 1.
///
/// The evidence view (step 11) tints each drawn part by its class and can hide the hypothetical
/// ones; the App reads the classes from here and holds none of its own.
public enum Evidence: Sendable, Equatable, CaseIterable {
    case survives
    case reconstructed
    case hypothetical

    /// The 30 surviving gears [F2021-SI Table S8], 27 of them in Fragment A [F2021 p.1].
    public static let survivingGears: Set<String> = [
        "a1", "b1", "b2", "b3", "c1", "c2", "d1", "d2", "e1", "e2", "e3", "e4", "e5", "e6", "f1",
        "f2", "g1", "g2", "h1", "h2", "i1", "k1", "k2", "l1", "l2", "m1", "m2", "o1", "q1", "r1",
    ]  // [F2021-SI Table S8]

    /// The lost gears that the surviving trains need: m3 turns e3 for the Saros train, n1 takes
    /// the Metonic train from m2 to the Metonic pointer [F2021-SI §1.2: the Metonic and Saros
    /// gearing is "forced by the data"], and n3 turns the surviving o1 for the Games dial
    /// [F2008-SI p.22]. n2 and p1, p2 and the Callippic output gear are the Callippic train, "not
    /// forced by the data" [F2021-SI §1.2]: hypothetical.
    public static let forcedGears: Set<String> = ["m3", "n1", "n3"]

    /// The fragment a surviving gear is in: "Fragment A contains 27 of the surviving 30 gears,
    /// with a single gear in each of Fragments B, C and D" [F2021 p.1]: o1 in B [F2008-SI Fig. 13],
    /// q1 in C [F2006-SN Notes 3], r1 in D [F2021-SI Fig. S13]. Nil for a lost gear.
    public static func fragment(ofGear label: String) -> String? {
        guard survivingGears.contains(label) else { return nil }
        return switch label {
        case "o1": "B"
        case "q1": "C"
        case "r1": "D"
        default: "A"
        }
    }

    /// A gear's class by its 2021 label (`GearSpec.label`).
    public static func gear(_ label: String) -> Evidence {
        if survivingGears.contains(label) { return .survives }
        if forcedGears.contains(label) { return .reconstructed }
        return .hypothetical
    }

    /// Every drawn part that isn't a gear, by kind.
    public enum Part: Sendable, Equatable, CaseIterable {
        // The back.
        /// The back plate: its dials' pieces are in Fragments A, B, E, F, 24 and 25 [IAM2016 §1.3].
        case backPlate
        /// The back dials' engraved scales but the Callippic's, the eclipse glyphs and the dials'
        /// other inscriptions, on the plate's surviving pieces [IAM2016 §1.3, §4.4; F2014].
        case backMarkings
        /// The letters the editions restore in the four long inscriptions, where the plates are
        /// lost or worn [IAM2016 §3–6; IJ2019]: drawn only by the evidence view (step 27e).
        case restoredText
        /// The dials' markings lost on the fragments, drawn from the calendar, the Eclipse Year
        /// Model and the even scales where the editions read nothing (`MarkingEvidence`; step 27f),
        /// and the floor round the holes under the calendar ring that don't show in the CT [CE2019].
        case lostMarkings
        /// The Callippic dial's scale: no physical evidence [F2021-SI §1.2].
        case callippicScale
        /// The arbors behind b1: no source here says which survive.
        case backArbor
        /// The stepped stud k1 and k2 turn on, planted in e3: "the two wheels are mounted on a
        /// stepped stud, so that they turn about different centres", "seen only by radiography"
        /// [W2005b p.61]. Its widths are measured on the CT (ours, step 46).
        case lunarTableStud
        /// The block on e3's back beside k1, with a peg through it: seen on Fragment A's CT
        /// (ours, step 46), in no paper read here (`LunarTable.block`, step 47).
        case lunarTableBlock
        /// The piece that closed k2's slot at the rim: lost. The slot "was originally closed at
        /// the outer end; its present appearance is due to the loss of a small piece that once
        /// closed the end of the slot and included the missing tooth" [W2005b p.61] (step 46).
        case lostSlotPiece
        /// The arbors that carry only the Callippic train's gears (axis p and the Callippic
        /// dial's): hypothetical, as that train is, "not forced by the data" [F2021-SI §1.2].
        case callippicArbor
        /// The pin on k1's face that rides in k2's slot: "the pin on gear k1 and the slot on k2
        /// can just be seen" on Fragment A's back face, A-2 [FJ2012 Fig. 9].
        case lunarPin
        /// The Metonic spiral pointer survives in part, with its follower pin [ASCE2014 §2.1;
        /// FJ2012 §2.8].
        case metonicPointer
        /// The Saros spiral pointer is lost [ASCE2014 §1].
        case sarosPointer
        /// What carries the Metonic pointer, at its hub end in Fragment B: the shaft's square end,
        /// the head cap, and the bracket's base and one side [ASCE2014 §2.1, Fig. 4].
        case metonicPointerFixing
        /// The Metonic bracket's square pin, "today lost", and the Saros pointer's fixing, where
        /// "a similar construction is thought to have existed" [ASCE2014 §2.1].
        case lostPointerFixing
        /// The hub of the broken-off Exeligmos pointer survives [FJ2012 §2.8, Fig. 24B].
        case exeligmosPointer
        /// The Games pointer: lost. Only the Metonic and Exeligmos pointers survive [FJ2012 §2.8].
        case smallPointer
        /// The Callippic pointer: its dial is hypothetical.
        case callippicPointer
        /// k2's bridge and its lug: "part of this survives along with a pierced lug and pin for
        /// attachment to e3" [FJ2012 §2.4.3, Fig. 9]. The bridge's width and thickness are the CT's; the lug's place is chosen (step 46).
        case lunarTableFixing
        /// The Main Plate, the gearing's frame plate, in Fragment A [W2006 p.324–325; F2021-SI §5.5.2].
        case mainPlate
        /// b1's four brackets and five spacers, and the spacer on axis d: in the CT of Fragment A
        /// [F2021-SI §5.5.2, Fig. S16a–c].
        case frameFitting
        /// The two supports of the bridge over d1: "only the supports with their wedge and slot
        /// fittings remain" [P1974 p.30], seen on Fragment A's CT (`BridgeOverD1`, step 47).
        case d1BridgeSupport
        /// The bridge's top over d1: "now lacking" [P1974 p.30].
        case lostD1Bridge
        /// The wooden case: parts of it survive in Fragments A, F and 14 [FJ2012 §1.4.1; W2006
        /// p.324–325].
        case caseWood
        /// The battens behind the Main Plate's side edges: one is stuck to its back in Fragment A
        /// [W2006 p.324].
        case batten
        /// The rails behind the Parapegma Plates' dial-side edges: this project's interpretation of
        /// "the wooden frame" they were riveted to [IAM2016 §3.9] (step 23a).
        case parapegmaRail
        /// The rivet through the lower Parapegma Plate: it survives in Fragment 20, "at the
        /// exact midpoint of PP2's upper edge" [IAM2016 §3.9].
        case parapegmaRivet
        /// The upper plate's rivet: lost, taken the same, the plates being "riveted to the wooden
        /// frame housing the gearwork by rivets like the one in Fragment 20" [IAM2016 §3.9].
        case lostParapegmaRivet
        /// The Dial Plate's lower left sliding catch and the upper right bearing on the Parapegma
        /// Plates, the ones that survive, in Fragment C [IAM2016 §3.2, §3.9].
        case dialPlateCatch
        /// The Back Cover: pieces of it, with its inscription, in Fragments A, B, E and 19
        /// [IAM2016 §5.2].
        case backCover
        /// The Back Cover's bottom right catch, in Fragment F [FJ2012 §1.4.1], though IAM2016 §5.2
        /// notes that piece may be from another plate.
        case backCoverCatch
        /// The other catches and bearings, on the Dial Plate and the Back Cover: lost, taken the
        /// same as the surviving one, "probably such catches in all four corners" [IAM2016 §3.2].
        case lostCatch
        /// The Front Cover's plate, with its inscription: Fragment G and small fragments
        /// [IAM2016 §6.1].
        case frontCover
        /// The moulding round the Front Cover: Fragment 3 survives, but framing the cover is the
        /// 2021 model's suggestion [F2021-SI §2.4.2].
        case frontCoverMoulding

        // The front plates and b1.
        /// The Dial Plate round the dial, with the zodiac and the calendar ring's sink: Fragment C,
        /// measured [CE2019; IAM2016 §1.5 (7)].
        case dialPlate
        /// The calendar ring and its engraving: Fragment C [IAM2016 §3].
        case calendarRing
        /// The peg that holds the ring in a hole: no source here says it survives.
        case calendarRingPeg
        /// The Parapegma Plates: their inscription is in Fragment C and fragments 9, 20, 22 and 28
        /// [IAM2016 §1.3].
        case parapegmaPlate
        /// The pillars on b1: four survive, two long and two short [F2021-SI p.31, by Fig. S11].
        case pillar
        /// The pins through the pillars' ends: lost, but the ends are "pierced ... for retaining
        /// pins" [F2021-SI §5.2].
        case pillarPin
        /// Fragment D's disk, D-plate and arbor, and the rivets joining the disk to r1
        /// [F2021-SI §5.4, Fig. S14; FJ2012 §3.6.2].
        case fragmentD
        /// The cross pin through the arbor's end: the hole is there, "where a pin would have held
        /// the plate in place" [F2021-SI §5.4].
        case fragmentDPin
        /// The pierced block on Spoke D [F2021-SI Fig. S12d].
        case spokeDBlock
        /// The pin through the block: lost, but the block "is pierced to accommodate a fixing
        /// pin" [F2021-SI §6.2.6].
        case blockPin
        /// b1's central disk and the rivet joining each spoke to it, Spoke C's raised flat and
        /// the ring its hole sits in, in Fragment A [F2021-SI Fig. S12, §6.2.2; FJ2012 §2.6].
        case spokeFixing
        /// The crank's axle: lost. "Only the keyway for the input remains" [FJ2012 §1.4.1], the
        /// rectangular hole through a1, 5.6 mm by 7.4 mm, "so that an axle could be fitted"
        /// [P1974 p.27]: the socket is a1's, and shows there was an axle.
        case crankAxle
        /// The crank's knob: nothing of it survives (`Crank`).
        case crankKnob
        /// The Strap and the Circular Plate: none of either survives, but the pillars' shoulders and
        /// pierced ends show plates were carried on them: "a rectangular plate carried by the short
        /// pillars, the Strap, and a circular plate carried by the long pillars" [F2021-SI §5.2].
        case strap
        case circularPlate
        /// The Date tube, from the Circular Plate's front to the Date ring, which it carries.
        case dateTube
        /// The fixed tube through b1, which b1 turns on and the fixed gears stand on: Wright
        /// "observed that b1 turns on a bearing attached to a central pipe, fixed to the Main
        /// Plate" [FJ2012 §3.5]; "there is clear evidence for this in Fragment A"
        /// [F2021-SI §6.2.6]. Its length in front of b1 is the 2021 model's.
        case fixedTube
        /// The central arbor, one part from b3 to the Moon phase cylinder (step 32): its back
        /// end survives, "the arbor below in fragment A: approximately 4.0 mm" [W2006 p.328]
        /// (recommended, owner OK'd, 2026-12-11, step 45).
        case centralArbor

        // The front's gearing and display.
        /// The planets', the nodes' and the true Sun's arbors, tubes, pins, followers, the mean
        /// Sun's bar and tube, the Circular Plate's sub-plate, studs and fixings: no trace survives but
        /// r1 and Fragment D's parts [F2021-SI §5, §6.2.2] and the fixed tube (`fixedTube`).
        case frontGearing
        /// The planets' rings with their stones: hypothetical, as their trains.
        case planetRing
        /// The true Sun's ring, pointer, post, golden sphere and rays, with its eclipse-limit marks.
        case trueSun
        /// The Date ring and pointer, carried on the Date tube: no source here says they survive.
        case datePointer
        /// The Moon pointer, its phase sphere and the sphere's arbor. The
        /// pointer's part of the cylinder "is missing" [F2021-SI p.9], the sphere "has since fallen
        /// out" [W2006 p.327]; q1 and the cylinder that held them survive (`moonCylinder`).
        case moonPointer
        /// The lunar-day pointer of the 354 ring [BTDR2020]: hypothetical, as its train.
        case lunarDayPointer
        /// The Dragon Hand: "a hypothetical addition" [F2021 p.6].
        case dragonHand
        /// The Earth's dome at the display's center: drawn in [F2021 Fig. 7], with no evidence.
        case earthDome
        /// The Moon phase cylinder: survives in Fragment C, with its three holes, its rim, and
        /// the two cheeks and cross-pin of the sphere's arbor [W2006 p.326; IAM2016 §3, p.73].
        /// The class is the piece's, at its size, in both arrangements
        /// (`ReconstructionOptions.MoonCylinder`): with the rod on the front the drum is drawn
        /// without the round hole and the cheeks, and is still classed surviving (recommended,
        /// owner OK'd, 2026-12-11, step 41).
        case moonCylinder
        /// The spacer on the cylinder's back: lost; the solder that held it survives as a
        /// part-circular trace [F2021-SI §5.5.2, Fig. S16d].
        case moonCylinderSpacer
        /// The rod across the cylinder's front that turns the sphere in the 2021 pictures
        /// [F2021 Figs. 6f, 7]: no evidence; Fragment C has the arbor's groove and cheeks behind
        /// the disc [W2006 pp.326–327] (owner, 2026-12-11, step 41).
        case phaseRod
        /// The pin, stud and bridge of Carman & Di Cocco's phase device, with its three lost
        /// gears: a conjecture [CDC2016 §3]; Fragment C shows "no trace" of where the two extra
        /// gears' arbor was planted [CDC2016 §2] (step 43).
        case phaseAnomaly
    }

    public static func part(_ part: Part) -> Evidence {
        switch part {
        case .caseWood, .batten, .parapegmaRivet, .dialPlateCatch, .backCover, .backCoverCatch, .frontCover,
             .backPlate, .mainPlate, .frameFitting, .d1BridgeSupport, .backMarkings, .metonicPointer, .metonicPointerFixing, .exeligmosPointer, .dialPlate, .calendarRing, .parapegmaPlate, .pillar,
             .fragmentD, .spokeDBlock, .spokeFixing, .lunarTableFixing, .lunarTableStud, .lunarTableBlock, .lunarPin, .fixedTube, .centralArbor, .moonCylinder:
            .survives
        case .parapegmaRail, .lostParapegmaRivet, .crankAxle, .lostCatch, .restoredText, .lostMarkings, .frontCoverMoulding, .backArbor, .lostSlotPiece, .sarosPointer, .lostPointerFixing, .smallPointer, .calendarRingPeg, .pillarPin, .fragmentDPin, .blockPin, .strap, .circularPlate, .dateTube,
             .datePointer, .moonPointer, .moonCylinderSpacer, .lostD1Bridge:
            .reconstructed
        case .callippicScale, .callippicPointer, .callippicArbor, .crankKnob, .frontGearing, .planetRing, .trueSun,
             .lunarDayPointer, .dragonHand, .earthDome, .phaseRod, .phaseAnomaly:
            .hypothetical
        }
    }
}
