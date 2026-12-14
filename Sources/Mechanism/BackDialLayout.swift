#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The back dials' shapes on the plate: the two spirals, the three small dials, and which way
/// each pointer stands for a moment. Angles here are as the dials are read, from the back:
/// degrees clockwise from 12 o'clock seen from the back. Positions are `PlanePoint`s, seen from
/// the front like everything else (CLAUDE.md, "Units"). Built in step 3a (docs/features/layout.md).
public enum BackDialLayout {
    /// The slots the pointer-followers run in are about 1.5 mm wide [IAM2016 §1.5 (4)].
    public static let slotWidth = 1.5  // [IAM2016 §1.5 (4)]

    /// A spiral dial made of half circles, as the CT shows both back spirals [ASCE2014;
    /// IAM2016 §1.5]: the half circles of the half the spiral starts in are centered half a pitch
    /// from the pointer's axis, away from the start; the others are centered on the axis. So each
    /// half circle is half a pitch larger than the one before, and the slot is continuous.
    public struct Spiral: Sendable, Equatable {
        public let name: String
        /// The pointer's axis (`BackLayout.axes`).
        public let axis: String
        public let turns: Int
        public let cells: Int
        /// Where the slot starts, the inner end: degrees clockwise from 12 seen from the back.
        public let start: Double
        /// Half the distance between neighboring turns: the offset of the other center.
        public let halfPitch: Double
        /// The radius of the last (outermost) half circle, to the slot's center line.
        public let outerRadius: Double

        public var center: PlanePoint { BackLayout.axis(axis).position }

        /// One half circle of the slot's center line.
        public struct HalfCircle: Sendable, Equatable {
            public let center: PlanePoint
            public let radius: Double
            /// Degrees clockwise from 12 seen from the back: from `from` to `from + 180`.
            public let from: Double
        }

        /// The half circles, innermost first: two per turn.
        public var halfCircles: [HalfCircle] {
            let inner = outerRadius - Double(2 * turns - 1) * halfPitch
            let offset = center.movedSeenFromBack(halfPitch, clockwiseFromTwelve: start + 180)
            return (0..<(2 * turns)).map { k in
                HalfCircle(center: k.isMultiple(of: 2) ? offset : center,
                           radius: inner + Double(k) * halfPitch, from: start + 180 * Double(k))
            }
        }

        public var cellsPerTurn: Double { Double(cells) / Double(turns) }

        /// Where the slot's center line crosses the line from the axis at `degrees` past the
        /// start (0 ... 360 × turns): where the pointer-follower sits, and where a cell divider
        /// meets the slot.
        public func slotPoint(degreesPastStart degrees: Double) -> PlanePoint {
            let k = min(max(Int((degrees / 180).rounded(.down)), 0), 2 * turns - 1)
            let half = halfCircles[k]
            let direction = start + degrees
            // The ray from the axis, u, meets the circle |axis + t·u − c| = r at t > 0.
            let ux = -sin(direction * .pi / 180), uy = cos(direction * .pi / 180)  // seen from the front
            let wx = center.x - half.center.x, wy = center.y - half.center.y
            let along = wx * ux + wy * uy
            let t = -along + (along * along - (wx * wx + wy * wy - half.radius * half.radius)).squareRoot()
            return PlanePoint(x: center.x + t * ux, y: center.y + t * uy)
        }

        /// The pointer's direction for a reading in cells from the start of cell 1, degrees
        /// clockwise from 12 seen from the back, 0 ..< 360: cells are equal angles about the axis.
        public func pointerAngle(cells reading: Double) -> Double {
            (start + reading / cellsPerTurn * 360).truncatingRemainder(dividingBy: 360)
        }

        /// The distance between neighboring turns of the slot.
        public var pitch: Double { 2 * halfPitch }

        /// Where the pointer-follower sits for a reading in cells (0 ... `cells`): in the slot, on
        /// the line the pointer points along, in the turn the reading is in. A reading that wraps
        /// from the last cell to the first puts it back on the innermost turn: the pointer reset. A
        /// reading of exactly `cells` is the slot's outer end, where a manual reset stops it.
        public func followerPoint(cells reading: Double) -> PlanePoint {
            slotPoint(degreesPastStart: reading / cellsPerTurn * 360)
        }

        /// The point `radius` from the axis in the direction `degrees` past the start.
        func point(radius: Double, degreesPastStart degrees: Double) -> PlanePoint {
            center.movedSeenFromBack(radius, clockwiseFromTwelve: start + degrees)
        }

        /// Where the scale starts in the direction `degrees` past the start: the slot's outer edge.
        func scaleInnerRadius(degreesPastStart degrees: Double) -> Double {
            slotPoint(degreesPastStart: degrees).distance(to: center) + slotWidth / 2
        }

        /// How far out the scale reaches in the direction `degrees` past the start, to its outer
        /// edge. The scale runs along the outside of the slot, filling the strip up to the next turn
        /// and then once round outside the last turn [IAM2016 p.140]; that last strip is taken as
        /// wide as the others.
        func scaleOuterRadius(degreesPastStart degrees: Double) -> Double {
            let next = degrees + 360 <= 360 * Double(turns)
                ? slotPoint(degreesPastStart: degrees + 360).distance(to: center)
                : slotPoint(degreesPastStart: degrees).distance(to: center) + pitch  // chosen: as wide as the others (step 5b)
            return next - slotWidth / 2
        }

        /// How far `p` is from the slot's center line.
        public func distanceToSlotLine(_ p: PlanePoint) -> Double {
            halfCircles.map { half in
                // The half circle covers directions `from` ... `from + 180` about its own center, seen
                // from the back; outside that, the nearest point is one of its ends.
                let dx = -(p.x - half.center.x), dy = p.y - half.center.y  // seen from the back
                let direction = (atan2(dx, dy) * 180 / .pi - half.from).truncatingRemainder(dividingBy: 360)
                let along = direction < 0 ? direction + 360 : direction
                if along <= 180 { return abs(p.distance(to: half.center) - half.radius) }
                let ends = [half.from, half.from + 180].map {
                    half.center.movedSeenFromBack(half.radius, clockwiseFromTwelve: $0)
                }
                return min(p.distance(to: ends[0]), p.distance(to: ends[1]))
            }.min()!
        }
    }

    /// The engraved radial line at each cell's start and at the last cell's end, across the scale
    /// from the slot's edge to the scale's outer edge. They point at the pointer's axis, though
    /// half the slot is drawn from the other center [ASCE2014 §4]. Where the two spirals' scales
    /// would overlap, near the plate's middle [IAM2016 p.140], the strip between the two slots is
    /// shared: a line stops where its spiral's half ends (`isInOwnScale`).
    /// A line the other spiral would leave no room for is left out.
    public static func cellDividers(of spiral: Spiral) -> [(cell: Int, inner: PlanePoint, outer: PlanePoint)] {
        (0...spiral.cells).compactMap { cell in
            let degrees = Double(cell) * 360 / spiral.cellsPerTurn
            let inner = spiral.scaleInnerRadius(degreesPastStart: degrees)
            var outer = spiral.scaleOuterRadius(degreesPastStart: degrees)
            while outer > inner, !isInOwnScale(spiral.point(radius: outer, degreesPastStart: degrees), of: spiral) {
                outer -= 0.05
            }
            guard outer > inner else { return nil }
            return (cell, spiral.point(radius: inner, degreesPastStart: degrees),
                    spiral.point(radius: outer, degreesPastStart: degrees))
        }
    }

    /// The scale's outer edge round the last turn, as runs of points 2° apart, broken where it
    /// would leave its spiral's half of a shared strip (`isInOwnScale`).
    public static func scaleOuterEdge(of spiral: Spiral) -> [[PlanePoint]] {
        var runs: [[PlanePoint]] = [[]]
        let last = 360 * Double(spiral.turns - 1)
        for degrees in stride(from: last, through: last + 360, by: 2) {
            let p = spiral.point(radius: spiral.scaleOuterRadius(degreesPastStart: degrees), degreesPastStart: degrees)
            if !isInOwnScale(p, of: spiral) {
                if !runs[runs.count - 1].isEmpty { runs.append([]) }
            } else {
                runs[runs.count - 1].append(p)
            }
        }
        return runs.filter { $0.count > 1 }
    }

    /// How far an engraved line or letter keeps from a slot's edge, and, in a shared strip, how
    /// far apart the two spirals' engraving keeps.
    public static let engravingClearance = 0.3  // chosen: not published (step 5b)
    /// How wide every engraved line is cut: the scales' strokes, the dividers, the ring marks.
    /// Kept here so the letters' clearance tests read the same width the App cuts.
    public static let engravingWidth = 0.25   // chosen: not published (step 5b)

    /// Whether `p` may carry `spiral`'s engraving: nearer its own slot than the other spiral's, by
    /// `engravingClearance`. Near the plate's middle the two outermost slots meet, and the strip
    /// between them is shared: the cells beside the junction take the half next to their own slot,
    /// each spiral's lines stopping short of the middle, as IAM2016's reconstruction draws it
    /// [IAM2016 Fig. 4.1]: here the Metonic cells 234–235 and 189–190 (191 loses 0.2 mm at one edge) and the Saros cells 168–170
    /// and 221–223 lose part of their strip (`BackInscriptionTests`). Elsewhere the other slot is far, and the whole scale is the spiral's own.
    public static func isInOwnScale(_ p: PlanePoint, of spiral: Spiral) -> Bool {
        let other = spiral == metonic ? saros : metonic
        return spiral.distanceToSlotLine(p) + engravingClearance <= other.distanceToSlotLine(p)
    }

    /// How far out a cell's own scale reaches along the line through its middle: its scale's outer
    /// edge, or, in a shared strip, where its half ends.
    public static func ownScaleOuterRadius(of spiral: Spiral, degreesPastStart degrees: Double) -> Double {
        let inner = spiral.scaleInnerRadius(degreesPastStart: degrees)
        var outer = spiral.scaleOuterRadius(degreesPastStart: degrees)
        while outer > inner, !isInOwnScale(spiral.point(radius: outer, degreesPastStart: degrees), of: spiral) {
            outer -= 0.02
        }
        return outer
    }

    /// The Metonic spiral: 235 months in 5 turns [F2006; F2008]. It starts straight down, where the
    /// pointer stands when Metonic year 1 begins [F2008-SI p.21; J2020 §5]; turns 7.5 mm apart,
    /// the half circles on the left seen from the back centered 3.75 mm above n [IAM2016 §1.5 (4);
    /// ASCE2014 measured 7.34 and 3.67]. Its outer half circle is 72.25 mm: IAM2016 adopts 73 ± 1.5,
    /// and 72.25 makes its end meet the Saros spiral's, as they probably did [J2020 §2].
    public static let metonic = Spiral(name: "metonic", axis: "n", turns: 5, cells: 235,  // [F2008]
                                       start: 180,                                       // [F2008-SI p.21; J2020 §5]
                                       halfPitch: 3.75,                                  // [IAM2016 §1.5 (4)]
                                       outerRadius: 72.25)                               // chosen within [IAM2016 §1.5 (4)] so the ends meet [J2020 §2] (step 3a)

    /// The Saros spiral: 223 months in 4 turns [F2006], clockwise from inside to outside, starting
    /// and ending directly above g [J2020 §2]; turns 8.2 mm apart, the half circles on the right
    /// seen from the back centered 4.1 mm below g [IAM2016 §1.5 (5)]. Its outer half circle is
    /// 72.25 mm (IAM2016: 73 ± 2), meeting the Metonic spiral's end.
    public static let saros = Spiral(name: "saros", axis: "g", turns: 4, cells: 223,  // [F2006]
                                     start: 0,                                       // [J2020 §2]
                                     halfPitch: 4.1,                                 // [IAM2016 §1.5 (5)]
                                     outerRadius: 72.25)                             // chosen within [IAM2016 §1.5 (5)] so the ends meet [J2020 §2] (step 3a)

    /// A small round dial inside a spiral, with a pointer turning about its center.
    public struct SubsidiaryDial: Sendable, Equatable {
        public let name: String
        public let axis: String
        public let radius: Double
        /// Where the pointer stands at the dial's zero reading, degrees clockwise from 12 seen from the back.
        public let zero: Double
        public let runsClockwise: Bool
        /// The engraved radii dividing the dial, degrees clockwise from 12 seen from the back.
        public let dividers: [Double]
        public let isHypothetical: Bool

        public var center: PlanePoint { BackLayout.axis(axis).position }

        /// The pointer's direction for a reading in turns from zero, 0 ..< 360.
        public func pointerAngle(turns: Double) -> Double {
            let angle = zero + (runsClockwise ? 360 : -360) * turns
            let wrapped = angle.truncatingRemainder(dividingBy: 360)
            let positive = wrapped < 0 ? wrapped + 360 : wrapped
            // A hair below 0 can round up to 360 as a double.
            return positive < 360 ? positive : 0
        }
    }

    /// The Games (Olympiad) dial: four years, running anticlockwise seen from the back, year 1 in
    /// the lower right quadrant [J2020 §2]; its pointer straight down when Metonic year 1 begins
    /// [F2008-SI p.21; J2020 §5]. Its dividers are turned about 7–8° anticlockwise from 12, 3, 6
    /// and 9 o'clock [J2020 §2]: 7.5°, `BackDials.gamesDividerTilt`. Radius measured on [F2008
    /// Fig. 2] by its scale bar.
    public static let games = SubsidiaryDial(
        name: "games", axis: "o", radius: 12.1,                                  // measured [F2008 Fig. 2]
        zero: 180, runsClockwise: false,                                         // [J2020 §2, §5]
        dividers: (0..<4).map { 180 - BackDials.gamesDividerTiltDegrees + 90 * Double($0) },  // [J2020 §2]
        isHypothetical: false)

    /// The Callippic dial: wholly hypothetical [F2021-SI p.2]. Four quarters, its pointer turning
    /// clockwise [J2020 §2], straight down with the Metonic and Games pointers [J2020 §5]; its
    /// dividers' orientation is unknown [J2020 §2], so they are taken straight. A little smaller
    /// than the Games dial, which it mirrors: on this side the innermost turn comes closer, and
    /// the skipped-day numerals inside it need the room (step 25a).
    public static let callippic = SubsidiaryDial(
        name: "callippic", axis: "callippic", radius: 10.5,                      // chosen: clear of the skipped days (step 25a)
        zero: 180, runsClockwise: true,                                          // [J2020 §2, §5]
        dividers: [0, 90, 180, 270],                                             // chosen: unknown [J2020 §2] (step 3a)
        isHypothetical: true)

    /// The Exeligmos dial: three sectors divided at 1, 5 and 9 o'clock, its cycle beginning at
    /// 1 o'clock and the pointer turning clockwise [J2020 §2]. Radius measured on [F2008 Fig. 2].
    public static let exeligmos = SubsidiaryDial(
        name: "exeligmos", axis: "i", radius: 12.9,                               // measured [F2008 Fig. 2]
        zero: 30, runsClockwise: true,                                            // [J2020 §2]
        dividers: [30, 150, 270],                                                 // [J2020 §2]
        isHypothetical: false)

    public static let subsidiaryDials = [games, callippic, exeligmos]

    // MARK: The Saros dial's fiducial marks

    /// One of the short radial lines engraved just inside the Saros dial's innermost turn.
    public struct FiducialMark: Sendable, Equatable {
        /// Its direction from the pointer's axis g: degrees clockwise from 12 seen from the back.
        public let degrees: Double
        /// Its end towards the axis, and its end at the slot's inner edge.
        public let inner: PlanePoint
        public let outer: PlanePoint
        /// Whether it is the one seen on the fragments.
        public let survives: Bool
    }

    /// How long a fiducial mark is: on Iversen's drawing the four are 6.3, 6.6, 6.8 and 6.3 mm
    /// [IJ2019 Fig. 1, by the drawing's 8.2 mm between turns], about as long as a cell is deep.
    public static let fiducialMarkLength = 6.5  // measured [IJ2019 Fig. 1] (step 37)

    /// The Saros dial's fiducial marks: "immediately inside the innermost turn of the Saros Dial
    /// slot, at the 3-o'clock orientation with respect to the pointer axis, is a short engraved
    /// radial line, presumed to be one of a set of four such marks at the 12-o'clock, 3-o'clock,
    /// 6-o'clock, and 9-o'clock orientations" [J2020 §2; IAM2016 pp.188–189, after F2008-SI
    /// pp.39–40]. They would mark the Full Moon Cycle: the pointer passes one about every 13.94
    /// months, 16 times in a Saros [J2020 §2]. Each runs from the slot's inner edge towards the
    /// axis, as Iversen draws all four [IJ2019 Fig. 1]; the one at 3 o'clock stops short of the
    /// Exeligmos dial's rim, which stands a little above 3 o'clock "probably to make room for"
    /// it [J2020 §2]. Only that one survives; the others are drawn as presumed (owner, 2026-12-11).
    public static let sarosFiducialMarks: [FiducialMark] = [0.0, 90, 180, 270].map { degrees in  // [J2020 §2]
        let edge = saros.slotPoint(degreesPastStart: degrees).distance(to: saros.center) - slotWidth / 2
        // Clear of the Exeligmos dial's engraved rim by the usual clearance, line edge to line edge.
        let keepOut = exeligmos.radius + engravingClearance + engravingWidth
        var inner = edge - fiducialMarkLength
        func touchesTheDial(_ from: Double) -> Bool {
            stride(from: from, through: edge, by: 0.05).contains {
                saros.point(radius: $0, degreesPastStart: degrees).distance(to: exeligmos.center) < keepOut
            }
        }
        while inner < edge, touchesTheDial(inner) { inner += 0.05 }
        return FiducialMark(degrees: degrees, inner: saros.point(radius: inner, degreesPastStart: degrees),
                            outer: saros.point(radius: edge, degreesPastStart: degrees),
                            survives: degrees == 90)  // [J2020 §2]
    }

    // MARK: Pointers

    /// A pointer's bar: its length, width across and thickness front to back, in millimeters.
    public struct PointerSize: Sendable, Equatable {
        public let length: Double
        public let width: Double
        public let thickness: Double
    }

    /// The spiral pointers. The Metonic one survives in part, about 52 × 4.3 × 2.3 mm with the
    /// follower pin at its end, broken where it met the shaft; the whole pointer slid through its
    /// bracket so the pin could follow the slot [ASCE2014 §2.1] (`SpiralPointerFixing`). Its full
    /// length isn't known: it is taken long enough to reach through both sides of the bracket,
    /// and a millimeter on, with the pin in the outermost turn. The Saros pointer is lost; taken
    /// the same. The length is from the guiding pin to the far end.
    public static let spiralPointer = PointerSize(
        length: metonic.outerRadius + spiralPointerTail,  // chosen: reaches through the bracket (step 35)
        width: 4.3, thickness: 2.3)                       // [ASCE2014 §2.1]

    /// How far past its axis a spiral pointer still reaches with the pin in the outermost turn.
    static var spiralPointerTail: Double { SpiralPointerFixing.halfLength + 1 }  // chosen: a millimeter past the bracket (step 35)

    /// The small dials' pointers, from their axis to a millimeter short of the dial's edge, with a
    /// short tail. Only the Exeligmos pointer's hub survives, broken off, 5.4 mm across and about
    /// 1.0 mm thick [FJ2012 §2.8]: the bars take its thickness; their width is chosen.
    public static func pointerSize(of dial: SubsidiaryDial) -> PointerSize {
        PointerSize(length: dial.radius - 1,  // chosen: a millimeter short of the dial's edge (step 5b)
                    width: 1.6,               // chosen: not published (step 5b)
                    thickness: 1.0)           // [FJ2012 §2.8]
    }

    /// From the axis to the tail's end: a millimeter past the hub, as before the hubs took the
    /// surviving one's size (recommended, owner OK'd, 2026-12-11).
    public static let smallPointerTail = smallPointerHubRadius + 1  // chosen: not published
    /// The Exeligmos pointer's hub is 5.4 mm across [FJ2012 §2.8]; the Games and Callippic
    /// pointers' are lost and taken the same (owner, 2026-12-11, step 35).
    public static let smallPointerHubRadius = 2.7 // [FJ2012 §2.8]
}

extension BackDials {
    /// The Games dial's dividers are turned 7.5° anticlockwise seen from the back from straight
    /// down [J2020 §2: "approximately 7–8°"]: a 48th of a turn, about a lunar month of the
    /// pointer's motion. Its year changes there, a month after the quarter turn.
    public static let gamesDividerTilt = Fraction(1, 48)  // [J2020 §2]
    public static var gamesDividerTiltDegrees: Double { gamesDividerTilt.doubleValue * 360 }

    // Where each pointer points on the plate: degrees clockwise from 12 seen from the back.
    public var metonicPointerAngle: Double { BackDialLayout.metonic.pointerAngle(cells: metonicCell.doubleValue) }
    public var sarosPointerAngle: Double { BackDialLayout.saros.pointerAngle(cells: sarosCell.doubleValue) }
    public var gamesPointerAngle: Double { BackDialLayout.games.pointerAngle(turns: olympiadTurns.doubleValue) }
    public var callippicPointerAngle: Double { BackDialLayout.callippic.pointerAngle(turns: callippicTurns.doubleValue) }
    public var exeligmosPointerAngle: Double { BackDialLayout.exeligmos.pointerAngle(turns: exeligmosTurns.doubleValue) }

    /// Where the pointer of one of `BackDialLayout.subsidiaryDials` points.
    public func pointerAngle(on dial: BackDialLayout.SubsidiaryDial) -> Double {
        switch dial {
        case BackDialLayout.games: gamesPointerAngle
        case BackDialLayout.callippic: callippicPointerAngle
        case BackDialLayout.exeligmos: exeligmosPointerAngle
        default: preconditionFailure("BackDials: no reading for the \(dial.name) dial")
        }
    }
}

extension PlanePoint {
    /// The point `distance` away in a direction given as degrees clockwise from 12 o'clock seen
    /// from the back, where left and right swap.
    public func movedSeenFromBack(_ distance: Double, clockwiseFromTwelve degrees: Double) -> PlanePoint {
        moved(distance, clockwiseFromTwelve: -degrees)
    }
}
