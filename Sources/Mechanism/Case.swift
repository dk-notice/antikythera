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
///   ch.3 p.52]: drawn as the walls round its edges, its back face flush with theirs, and a
///   rebate's ledge in front of it, so it can't fall in.
/// - **Main Plate:** on wooden battens along its side edges, fixed to the case's sides [W2006
///   p.324–325]; its ends reach the top and bottom walls.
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
/// The covers, on the front and back, are step 23b. Every size here not tagged is chosen.
public enum Case {
    // MARK: The box

    /// The walls' thickness: the back plate sat in a wooden frame "about 4 mm thick on all sides"
    /// [J2017 ch.3 p.52]; taken for the whole box.
    public static let wallThickness = 4.0  // [J2017 ch.3 p.52]

    /// The inside of the box, seen from the front: the back plate's rectangle, 171 mm wide
    /// [IAM2016 §1.5 (9)]. The front plates are 170.5 mm wide, so they sit 0.25 mm clear of the
    /// side walls.
    public static var inside: (minX: Double, maxX: Double, minY: Double, maxY: Double) { BackLayout.plate }

    /// The outside, seen from the front.
    public static var outside: (minX: Double, maxX: Double, minY: Double, maxY: Double) {
        (inside.minX - wallThickness, inside.maxX + wallThickness, inside.minY - wallThickness, inside.maxY + wallThickness)
    }

    /// The walls run front to back from the back plate's back face to the front plates' front
    /// face: the plates' faces are flush with the walls' edges. The covers (step 23b) stand
    /// beyond these.
    public static var depth: ClosedRange<Double> { BackLayout.backPlateBack...FrontLayout.plateFront }

    /// The rebate's ledge: a strip round the inside of the walls, in front of the back plate,
    /// which the plate rests against.
    public static let ledgeWidth = 3.0, ledgeDepth = 3.0  // chosen: not published (step 23a)
    public static var ledgeSpan: ClosedRange<Double> { BackLayout.backPlateFront...(BackLayout.backPlateFront + ledgeDepth) }

    // MARK: The Main Plate's battens

    /// A batten under each side edge of the Main Plate, on its back face, from under the plate out
    /// to the side wall it is fixed to, the box's whole height [W2006 p.324–325].
    public static let battenUnderPlate = 5.0, battenDepth = 4.0  // chosen: not published (step 23a)
    /// The right batten's extent across, seen from the front; the left one mirrors it.
    public static var battenX: ClosedRange<Double> { (Frame.mainPlate.maxX - battenUnderPlate)...inside.maxX }
    public static var battenSpan: ClosedRange<Double> { (BackLayout.mainPlateBack - battenDepth)...BackLayout.mainPlateBack }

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
}
