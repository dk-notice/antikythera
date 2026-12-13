import Foundation

/// The wooden case and what holds each plate in it (step 23a, docs/features/case.md).
///
/// The 2021 model's case is a simple box: its front and back faces are the plates' size, with the
/// Parapegma Plates above and below the Dial Plate filling the front [F2021-SI §6.1.3; IAM2016
/// §1.5 (9), §3.9; J2017 ch.3]. Small parts of its wood survive in Fragments A, F and 14 [FJ2012
/// §1.4.1]: in A, wood along the Main Plate's side edge and lower end, meeting at a mitred corner,
/// and a batten stuck to the plate's back along that side [W2006 p.324–325]. The parts were joined
/// by "pins, rivets, nails and sliding catches", never screws [FJ2012 §2.4.1].
///
/// Each plate is held as the evidence says:
/// - **Back plate:** in the case's back, in a frame of wood "about 4 mm thick on all sides" [J2017
///   ch.3 p.52]: drawn as the walls round its edges, running on behind it to hold the Back
///   Cover (step 23b), and a rebate's ledge in front of it, so it can't fall in.
/// - **Main Plate:** on wooden battens along its side edges, fixed to the case's sides [W2006
///   p.324–325]; its ends stop short of the top and bottom walls, with no wood drawn against
///   them (owner, 2026-12-12).
/// - **Parapegma Plates:** "riveted to the wooden frame housing the gearwork", by rivets like the
///   one at the exact middle of the lower plate's upper edge [IAM2016 §3.9, Fragment 20]. That
///   rivet is in the middle of the front, so there was wood behind the plates' edges beside the
///   dial: drawn as a rail across the case behind each plate's dial-side edge (our
///   interpretation), with a rivet through the middle of the edge into it.
/// - **Dial Plate:** held to the Parapegma Plates by sliding catches. A thumb button on the
///   front, through a hole, slides a flat bolt on the back a few millimeters, in a bearing
///   riveted along the plate's edge; engaged, the bolt runs past the edge into a bearing riveted
///   to the back of a Parapegma Plate, which juts past that plate's edge, so the Dial Plate can't
///   fall into the gearing when the bolt is drawn back [IAM2016 §3.2, §3.9]. One catch survives
///   (lower left) and one Parapegma Plate bearing (upper right); there were "probably such
///   catches in all four corners" [IAM2016 §3.2]. Drawn engaged.
/// - **The crank's axle:** through a hole in the right wall, its bearing; only "the keyway for
///   the input remains" [FJ2012 §1.4.1].
///
/// And the covers (step 23b), drawn only when asked for (`Plate.frontCover`, `Plate.backCover`):
/// - **Back Cover:** a bronze plate "about two millimeters thick" over the whole back, inscribed
///   on its inside face, "not flush with the Mechanism's back plate, in part at least because the
///   pointers of the back dials held them apart" [IAM2016 §5.1]. No hinges have been found
///   [IAM2016 §5.1]; Fragment F has a sliding catch in its bottom right corner, "similar to the
///   one" on the Dial Plate [FJ2012 §1.4.1, §3.9]; IAM2016 §5.2 notes it bears no inscription
///   and may belong to another plate. Drawn in the case's back, a little clear of the pointers, its back face flush with
///   the walls, which run back past the back plate to hold it; four catches, one in each corner,
///   their bolts in slots in the top and bottom walls.
/// - **Front Cover:** the 2021 model's: a detachable plate over the dial only, 128.8 mm square,
///   framed by a moulding like Fragment 3's [F2021-SI §2.4.2]. Drawn standing on the Dial Plate,
///   clear of every pointer; the frame's outside is the Dial Plate's height. How it was held on is
///   not known; it covers the Dial Plate's catches, so it comes off first.
///
/// Every size here not tagged is chosen.
public enum Case {
    // MARK: The box

    /// The walls' thickness: Price has the back dial plate overhanging "a wooden side wall of
    /// about 6.0 mm thickness" [P1974 p.15]; taken for the whole box. A general book's "about 4 mm"
    /// [J2017 ch.3 p.52], drawn until step 50, is no ranked source (docs/research.md, "The
    /// reference set").
    public static let wallThickness = 6.0  // [P1974 p.15]

    /// The inside of the box, seen from the front: the back plate's rectangle, 171 mm wide
    /// [IAM2016 §1.5 (9)]. The front plates are 170.5 mm wide, so they sit 0.25 mm clear of the
    /// side walls.
    public static var inside: (minX: Double, maxX: Double, minY: Double, maxY: Double) { BackLayout.plate }

    /// The outside, seen from the front.
    public static var outside: (minX: Double, maxX: Double, minY: Double, maxY: Double) {
        (inside.minX - wallThickness, inside.maxX + wallThickness, inside.minY - wallThickness, inside.maxY + wallThickness)
    }

    /// The walls run front to back from the Back Cover's back face to the front plates' front
    /// face: the front plates and the Back Cover are flush with the walls' edges. The back plate
    /// sits `backCoverStandOff` inside them, and the Front Cover stands beyond the front.
    public static var depth: ClosedRange<Double> { backCoverSpan.lowerBound...FrontLayout.plateFront }

    /// The rebate's ledge: a strip round the inside of the walls, in front of the back plate,
    /// which the plate rests against.
    public static let ledgeWidth = 3.0, ledgeDepth = 3.0  // chosen: not published (step 23a)
    public static var ledgeSpan: ClosedRange<Double> { BackLayout.backPlateFront...(BackLayout.backPlateFront + ledgeDepth) }

    // MARK: The Main Plate's battens

    /// A batten under each side edge of the Main Plate, on its back face, from under the plate out
    /// to the side wall it is fixed to, along the plate's whole length [W2006 p.324–325].
    public static let battenUnderPlate = 5.0, battenDepth = 4.0  // chosen: not published (step 23a)
    /// The battens' extent up and down: the plate's length, since they carry it alone and its
    /// ends stop short of the top and bottom walls.
    public static var battenY: ClosedRange<Double> { Frame.mainPlate.minY...Frame.mainPlate.maxY }
    /// The right batten's extent across, seen from the front; the left one mirrors it.
    public static var battenX: ClosedRange<Double> { (Frame.mainPlate.maxX - battenUnderPlate)...inside.maxX }
    public static var battenSpan: ClosedRange<Double> { (BackLayout.mainPlateBack - battenDepth)...BackLayout.mainPlateBack }
    /// Beyond the plate's side edge each batten rises to the plate's front face, so the plate sits
    /// in a rebate and wood lies against its edge out to the wall: Wright found "one piece lying
    /// against the preserved side edge" and read it as "a close-fitting rectangular case
    /// embracing the plate" [W2006 p.324]. Joined to the batten as one piece (chosen, step 50).
    public static var battenEdgeX: ClosedRange<Double> { Frame.mainPlate.maxX...inside.maxX }
    public static var battenEdgeSpan: ClosedRange<Double> { BackLayout.mainPlateBack...BackLayout.mainPlateFront }

    // MARK: The rails behind the Parapegma Plates

    /// The Dial Plate's top and bottom edges, where the Parapegma Plates meet it.
    public static var dialEdge: Double { FrontLayout.dialPlate.maxY }

    /// A Parapegma Plate's catch bearing: on the plate's back at its dial-side edge, `bearingOnPlate`
    /// over the plate and `bearingPast` past its edge, behind the Dial Plate.
    public static let bearingOnPlate = 1.5, bearingPast = 1.5   // chosen: not published (step 23a)

    /// The rail behind each Parapegma Plate: across the box from wall to wall, starting just
    /// beyond the catch bearings, so they fit between it and the edge.
    public static let railHeight = 10.0, railDepth = 6.0  // chosen: not published (step 23a)
    /// The upper rail's span up the face; the lower one mirrors it.
    public static var railY: ClosedRange<Double> { (dialEdge + bearingOnPlate)...(dialEdge + bearingOnPlate + railHeight) }
    public static var railSpan: ClosedRange<Double> { (FrontLayout.plateBack - railDepth)...FrontLayout.plateBack }

    /// A rivet through each Parapegma Plate into its rail, at the middle of the plate's dial-side
    /// edge [IAM2016 §3.9: Fragment 20's, on the lower plate; the upper one taken the same].
    public static let rivetRadius = 0.6, rivetIntoRail = 4.0  // chosen: not published (step 23a)
    /// The rivet's head stands this far proud of the plate, so it doesn't share the plate's face
    /// (two faces in one plane flicker as the renderer picks between them).
    public static let rivetHead = 0.1  // chosen: not published (step 23a)
    /// The upper rivet's center; the lower one mirrors it.
    public static var rivet: PlanePoint { PlanePoint(x: 0, y: (railY.lowerBound + railY.upperBound) / 2) }
    public static var rivetSpan: ClosedRange<Double> { (FrontLayout.plateBack - rivetIntoRail)...(FrontLayout.plateFront + rivetHead) }

    // MARK: The Dial Plate's catches

    /// A sliding catch near each corner of the Dial Plate, its bolt running up (top corners) or
    /// down (bottom ones) into a Parapegma Plate's bearing.
    public struct Catch: Sendable, Equatable {
        /// Across the face, seen from the front: the bolt's middle.
        public let x: Double
        /// +1 at the top corners, −1 at the bottom.
        public let side: Double
    }

    /// In from the plate's side edges.
    public static let catchInset = 8.0  // chosen: not published (step 23a)
    public static var catches: [Catch] {
        [-1.0, 1.0].flatMap { x in [1.0, -1.0].map { Catch(x: x * (FrontLayout.plateWidth / 2 - catchInset), side: $0) } }
    }

    /// Each catch's name (`Connections`): the lower left one, seen from the front, is the one that
    /// survives [IAM2016 §3.2, §3.9], named apart so the evidence view can tell it from the three
    /// taken the same (step 27e).
    public static func catchName(_ c: Catch) -> String {
        c.x < 0 && c.side < 0 ? "Dial Plate catch, lower left" : "Dial Plate catch"
    }
    /// Each Parapegma Plate bearing's name: the upper right one survives, at the right end of the
    /// upper plate's bottom edge [IAM2016 §3.9]. The lower left one may survive as a rivet hole
    /// and a "vestigial feature" IAM2016 calls "suitably positioned to be the remains of another
    /// bearing"; not confirmed, so it is taken the same as the other two.
    public static func catchBearingName(_ c: Catch) -> String {
        c.x > 0 && c.side > 0 ? "Parapegma catch bearing, upper right" : "Parapegma catch bearing"
    }

    /// The thumb button on the Dial Plate's front: a disc, `buttonFromEdge` in from the edge.
    public static let buttonRadius = 2.0, buttonHeight = 0.8, buttonFromEdge = 4.0  // chosen: not published (step 23a)
    /// The bolt on the back: a flat bar, from `boltFromEdge` in from the edge to `boltPast` past
    /// it, engaged.
    public static let boltWidth = 2.0, boltThickness = 0.6, boltFromEdge = 7.0, boltPast = 1.2  // chosen: not published (step 23a)
    /// The bearings, the Dial Plate's and the Parapegma Plate's: a block each side of the bolt and,
    /// for the Parapegma Plate's, a bridge behind it, so the bolt runs in a tunnel.
    public static let bearingCheek = 1.0, bridgeThickness = 0.4  // chosen: not published (step 23a)
    /// The Dial Plate's bearing runs along the bolt this far in from the edge.
    public static let dialBearing = 2.0...6.0  // chosen: not published (step 23a)

    /// Front to back: the bolt and the bearings' cheeks lie on the plates' back face; the bridge
    /// behind the bolt.
    public static var boltSpan: ClosedRange<Double> { (FrontLayout.plateBack - boltThickness)...FrontLayout.plateBack }
    public static var bridgeSpan: ClosedRange<Double> {
        (FrontLayout.plateBack - boltThickness - bridgeThickness)...(FrontLayout.plateBack - boltThickness)
    }
    public static var buttonSpan: ClosedRange<Double> { FrontLayout.plateFront...(FrontLayout.plateFront + buttonHeight) }

    // MARK: The crank's bearing

    /// The hole in the right wall the crank's axle turns in: on a1's axis, a little wider than the
    /// axle.
    public static var crankHoleRadius: Double { Crank.axleRadius + 0.2 }  // chosen: not published (step 23a)
    /// Where the hole's center is: at b1's 3 o'clock height, at a1's depth.
    public static var crankHole: (y: Double, z: Double) { (0, Crank.a1Center.front) }

    // MARK: The Back Cover

    /// "About two millimeters thick" [IAM2016 §5.1].
    public static let coverThickness = 2.0  // [IAM2016 §5.1]
    /// How far behind the back plate's back face the Back Cover's inside face is: the back
    /// dials' pointers held it off the plate [IAM2016 §5.1]. Their deepest part is the top of
    /// the spiral pointers' brackets (`SpiralPointerFixing.reach`); the cover is this clear of it
    /// (`CoverClearanceTests` checks it against the drawn scene).
    public static let backCoverClearance = 0.3  // chosen: not published (step 23b)
    public static var backCoverStandOff: Double { SpiralPointerFixing.reach + backCoverClearance }
    /// The Back Cover front to back.
    public static var backCoverSpan: ClosedRange<Double> {
        (BackLayout.backPlateBack - backCoverStandOff - coverThickness)...(BackLayout.backPlateBack - backCoverStandOff)
    }
    /// Between the Back Cover's edges and the walls, as between the front plates' and the walls.
    public static let coverClearance = 0.25  // chosen: as the front plates' (step 23b)
    /// The Back Cover, seen from the front: the inside of the box less the clearance.
    public static var backCover: (minX: Double, maxX: Double, minY: Double, maxY: Double) {
        (inside.minX + coverClearance, inside.maxX - coverClearance, inside.minY + coverClearance, inside.maxY - coverClearance)
    }

    /// The Back Cover's catches: one in each corner, as on the Dial Plate, `catchInset` in from
    /// the cover's sides, each bolt running up or down past the cover's edge into a slot in the
    /// wall. Only the bottom right one is evidenced [FJ2012 §1.4.1]; the others are taken the same,
    /// as on the Dial Plate.
    /// Each Back Cover catch's name: the bottom right one seen from the back (x < 0 here, seen from
    /// the front) is Fragment F's [FJ2012 §1.4.1], named apart (step 27e).
    public static func backCoverCatchName(_ c: Catch) -> String {
        c.x < 0 && c.side < 0 ? "Back Cover catch, bottom right" : "Back Cover catch"
    }
    public static var backCoverCatches: [Catch] {
        [-1.0, 1.0].flatMap { x in [1.0, -1.0].map { Catch(x: x * ((backCover.maxX - backCover.minX) / 2 - catchInset), side: $0) } }
    }
    /// The edge the Back Cover's bolts on one side run past, as a height: its top edge (`side` +1)
    /// or its bottom one (−1). Not mirrored: the plates reach 150 mm above b1's center and 164.5 mm
    /// below it (`BackLayout.plate`), so the bottom edge is lower than the top one is high.
    public static func backCoverEdge(side: Double) -> Double { side > 0 ? backCover.maxY : backCover.minY }
    /// The inside face of the top wall (`side` +1) or the bottom one (−1), as a height.
    public static func wallFace(side: Double) -> Double { side > 0 ? inside.maxY : inside.minY }
    /// Front to back: the thumb button on the cover's back face, the bolt and its bearing on its
    /// inside face.
    public static var backCoverButtonSpan: ClosedRange<Double> { (backCoverSpan.lowerBound - buttonHeight)...backCoverSpan.lowerBound }
    public static var backCoverBoltSpan: ClosedRange<Double> { backCoverSpan.upperBound...(backCoverSpan.upperBound + boltThickness) }
    /// The slot in the top and bottom walls each bolt runs into: a little wider and deeper than the
    /// bolt, and deep enough into the wood for the bolt's end.
    public static let slotClearance = 0.2  // chosen: not published (step 23b)
    public static var slotDepth: Double { boltPast - coverClearance + slotClearance }
    public static var slotSpan: ClosedRange<Double> {
        (backCoverBoltSpan.lowerBound - slotClearance)...(backCoverBoltSpan.upperBound + slotClearance)
    }

    // MARK: The Front Cover

    /// The cover's plate, square, over the dial only [F2021-SI §2.4.2].
    public static let frontCoverSide = 128.8  // [F2021-SI §2.4.2, p.12]
    /// The moulding round it: "In Fragment 3, there is a small section of decorative moulding
    /// 38.3 mm high ... We suggest that it might have framed the Front Cover" [F2021-SI p.12],
    /// read as how far the frame stands from the Dial Plate (owner, 2026-12-10, step 30). Its
    /// shape is the reconstruction's in [F2021-SI Fig. S5c] (owner, 2026-12-11, step 40): a wall
    /// standing on the Dial Plate at the frame's outside, a lip across the front from the wall to
    /// the plate's edge with a bead round the opening, and the wall's outside moulded, from the
    /// Dial Plate forward: a broad flat band, a hollow stepping in, a narrow flat, and a round at
    /// the front edge. The frame's outside is the Dial Plate's height (165 mm), so the wall
    /// stands just outside the calendar ring and the Dial Plate's thumb buttons; Fragment 3's
    /// own section, stood 38.3 mm high as printed in Fig. S5b, runs 18.8 mm sideways from foot to
    /// tip, about the 18.1 mm from here to the plate's edge (measured in step 40).
    public static var mouldingOutside: Double { FrontLayout.dialPlate.maxY }
    public static let mouldingWall = 1.3, mouldingLip = 1.3  // chosen: not published (step 23b)
    public static let beadWidth = 3.0, beadHeight = 1.0  // chosen: not published (step 23b)
    /// How far the moulding stands in front of the Dial Plate: Fragment 3's height (step 40; from
    /// step 23b it was chosen, 25.0 mm at the last, the least that cleared the Earth's dome). The
    /// front's tallest part, the dome, stands well short of the cover's plate
    /// (`CoverClearanceTests` keeps at least 0.3 mm).
    public static let mouldingDepth = 38.3  // [F2021-SI p.12]
    /// The moulded outside, by eye on [F2021-SI Fig. S5c], a perspective picture: the flat band's
    /// height from the Dial Plate (a little over half the whole), the hollow's radius, which is
    /// also how far it steps in, and the front round's radius; the narrow flat is what is left
    /// between the hollow and the round.
    public static let mouldingBand = 21.0, mouldingHollow = 4.0, mouldingRound = 4.0  // chosen: by eye on [F2021-SI Fig. S5c] (step 40)
    /// Inside, the wall slopes in under the hollow, from this far in front of the Dial Plate: a
    /// little below the hollow's ledge, so the wall keeps its thickness round the hollow. Below
    /// it the wall's inside is straight, and what turns on the dial has the room it had.
    public static var mouldingSlopeFrom: Double { mouldingBand - mouldingWall - 0.2 }  // chosen: not published (step 40)
    /// The moulding's lip front to back, and the wall's.
    public static var lipSpan: ClosedRange<Double> {
        (FrontLayout.plateFront + mouldingDepth - mouldingLip)...(FrontLayout.plateFront + mouldingDepth)
    }
    public static var mouldingWallSpan: ClosedRange<Double> { FrontLayout.plateFront...lipSpan.lowerBound }
    /// The cover's plate sits in the lip's opening, its face a little behind the lip's.
    public static let plateRecess = 0.5  // chosen: not published (step 23b)
    public static var frontCoverSpan: ClosedRange<Double> {
        (lipSpan.upperBound - plateRecess - coverThickness)...(lipSpan.upperBound - plateRecess)
    }
}
