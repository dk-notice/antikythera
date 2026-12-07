import Foundation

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
            return wrapped < 0 ? wrapped + 360 : wrapped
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

    /// The Callippic dial: wholly hypothetical [F2021-SI p.3]. Four quarters, its pointer turning
    /// clockwise [J2020 §2], straight down with the Metonic and Games pointers [J2020 §5]; its
    /// dividers' orientation is unknown [J2020 §2], so they are taken straight. The Games dial's size.
    public static let callippic = SubsidiaryDial(
        name: "callippic", axis: "callippic", radius: 12.1,                      // chosen: as the Games dial (step 3a)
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
}

extension PlanePoint {
    /// The point `distance` away in a direction given as degrees clockwise from 12 o'clock seen
    /// from the back, where left and right swap.
    public func movedSeenFromBack(_ distance: Double, clockwiseFromTwelve degrees: Double) -> PlanePoint {
        moved(distance, clockwiseFromTwelve: -degrees)
    }
}
