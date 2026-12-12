import Foundation

/// The frame the gearing is planted on (step 22): the Main Plate between b1 and the back gearing,
/// what holds b1 against it, and the spacer under d2. Its depth among the back gears is
/// `BackLayout`'s (`mainPlateMiddle`); the arbors' bearings in it are `BackLayout.shaft`'s.
///
/// What survives [F2021-SI §5.5.2, Fig. S16a–c; FJ2012 §2.4.1]: four brackets riveted to the Main
/// Plate whose tops hold down b1's periphery, so it can't rock on its arbor; five bronze-strip
/// spacers between b1 and the plate that b1 slides on, three riveted to the plate and the two
/// thinner ones, left and right, probably soldered; and a part-circular spacer on axis d,
/// soldered to the plate's back, separating d2 from it.
///
/// No paper gives these parts' sizes or places as numbers. Their places round b1 were measured on
/// Fragment A's CT [PAK2018] (docs/research.md, "Depths and places on the CT"; step 33), seen
/// from the front with 12 o'clock up: the gap in the spacers at the top is where m1 turns in
/// front of the plate, and the gap in the brackets on the right where a1 meets b1. The brackets'
/// sizes are chosen.
///
/// What holds the Main Plate itself, and the other plates, is the wooden case (step 23).
public enum Frame {
    // MARK: The Main Plate

    /// The Main Plate's width: "about 158 mm", from its one surviving side edge and the midline
    /// through the dials' arbors [W2006 p.325].
    public static let mainPlateWidth = 158.0  // [W2006 p.325]

    /// The Main Plate: a rectangle 158 mm wide, centered on the line b–n–g as the back plate is,
    /// and as tall as the back plate, so it carries every back arbor (height chosen: only one
    /// "small part of one end" survives [W2006 p.325]).
    public static let mainPlate: (minX: Double, maxX: Double, minY: Double, maxY: Double) = (
        -mainPlateWidth / 2, mainPlateWidth / 2, BackLayout.plate.minY, BackLayout.plate.maxY)  // height chosen (step 22)

    /// The axes with a hole drilled through the Main Plate, each as wide as its shaft
    /// (`BackLayout.shaftRadius(of:)`): where an arbor passes through (b, d, m) or ends at the
    /// plate's back face (l, c). An arbor that starts behind the plate ends half way into it, in
    /// a bearing not drilled through (`BackLayout.shaft`). The fixed tube stands on the plate's
    /// front face round b's hole, which the central arbor comes through.
    public static var mainPlateHoles: [BackLayout.Axis] {
        BackLayout.axes.filter {
            let shaft = BackLayout.shaft(of: $0)
            return shaft.lowerBound <= BackLayout.mainPlateBack && shaft.upperBound >= BackLayout.mainPlateFront
        }
    }

    /// The holes in the back plate: the arbors that carry a dial's pointer out through it.
    public static var backPlateHoles: [BackLayout.Axis] { BackLayout.axes.filter(\.carriesDial) }

    // MARK: b1's brackets

    /// A bracket riveted to the Main Plate's front face outside b1's teeth, standing up past b1's
    /// rim; a lip on its top reaches in over b1's teeth and holds b1 down.
    public struct Bracket: Sendable, Equatable {
        public let name: String
        /// Degrees clockwise from 12 o'clock, seen from the front: the bracket's middle.
        public let direction: Double
    }

    /// The four brackets, by their directions on Fragment A's CT (± 1.5°): upper left, right
    /// above a1, right below it, lower left.
    public static let brackets: [Bracket] = [303.5, 66.5, 116.0, 234.0].enumerated().map { k, direction in
        Bracket(name: "b1 bracket \(k + 1)", direction: direction)  // measured on the CT [PAK2018] (step 33)
    }

    /// Across the bracket (tangential): chosen.
    public static let bracketWidth = 6.0  // chosen: not published (step 22)
    /// The bracket's foot, out from b1's center: from 0.4 mm outside b1's tooth tips, 6 mm wide.
    public static let bracketFoot = (GearSpec.b1.tipRadius + 0.4)...(GearSpec.b1.tipRadius + 6.4)  // chosen (step 22)
    /// The lip over b1's teeth reaches in to 0.4 mm outside b1's root circle, so it holds the teeth
    /// down and passes over the long pillars, whose outer faces are flush with that circle
    /// (`FrontLayout.longPillars`), and over a1's tips (`Crank.tipsOut`).
    public static let lipInner = GearSpec.b1.rootRadius + 0.4  // chosen (step 22)
    public static let lipThickness = 1.0  // chosen: not published (step 22)

    /// The foot's span front to back: from the Main Plate's front face to the lip's front.
    public static var footSpan: ClosedRange<Double> { BackLayout.mainPlateFront...(FrontGearLayout.b1Front + lipThickness) }
    /// The lip's span: on b1's front face.
    public static var lipSpan: ClosedRange<Double> { FrontGearLayout.b1Front...(FrontGearLayout.b1Front + lipThickness) }

    // MARK: The spacers b1 slides on

    /// A bronze strip on the Main Plate's front face, under b1's rim's inner edge: an arc round
    /// b1's center.
    public struct Spacer: Sendable, Equatable {
        public let name: String
        /// Degrees clockwise from 12 o'clock seen from the front, from one end to the other.
        public let from: Double
        public let to: Double
        public let radii: ClosedRange<Double>
        /// Riveted to the plate; the others were probably soldered [F2021-SI Fig. S16b].
        public let isRiveted: Bool
    }

    /// On the CT the five strips form one ring, end to end, 51 to 58 mm from b: under the inner
    /// edge of b1's 7.8 mm rim (its root, 63.8, less the 56.0 [FJ2012 §2.6] where it starts), and reaching inside it. The
    /// three riveted strips are 4 to 5 mm across, the two thinner ones 2 to 3.
    public static let wideStrip = 52.5...57.0   // 4 to 5 mm across, 51 to 58 mm out on the CT [PAK2018] (step 33)
    public static let thinStrip = 54.0...56.5   // 2 to 3 mm across on the CT [PAK2018] (step 33)

    /// The five spacers, their ends as measured on the CT: upper left 280°–332°, left about
    /// 255°–310°, lower 136°–235°, right 77°–135°, upper right 50°–82°. Where two readings
    /// overlap (left and upper left, right and upper right) the strips are drawn meeting at the
    /// middle of the overlap, since they lie in one ring; and the upper left one's top end stops
    /// short of 332°, to clear m1.
    public static let spacers: [Spacer] = [
        Spacer(name: "b1 spacer upper left", from: 295, to: 329, radii: wideStrip, isRiveted: true),
        Spacer(name: "b1 spacer left", from: 255, to: 295, radii: thinStrip, isRiveted: false),
        Spacer(name: "b1 spacer lower", from: 136, to: 235, radii: wideStrip, isRiveted: true),
        Spacer(name: "b1 spacer right", from: 79.5, to: 135, radii: thinStrip, isRiveted: false),
        Spacer(name: "b1 spacer upper right", from: 50, to: 79.5, radii: wideStrip, isRiveted: true),
    ]  // measured on the CT [PAK2018] (step 33); the meeting points and the widths within their ranges chosen

    /// A spacer's span front to back: from the Main Plate's front face to b1's back face, which
    /// slides on it: 4.05 mm (2.8 to 4 on the CT).
    public static var spacerSpan: ClosedRange<Double> { BackLayout.mainPlateFront...(-FrontGearLayout.b1Front) }

    // MARK: The spacer under d2

    /// The part-circular spacer on axis d, between the Main Plate's back face and d2 [F2021-SI
    /// Fig. S16c]: a ring under d2's rim, open towards e, where e1 turns close to it (the opening's
    /// side and every size chosen).
    public static let dSpacerRadii: ClosedRange<Double> = {
        let d2 = GearSpec.back("d2")!
        return (d2.rootRadius - 6.0)...(d2.rootRadius - 3.0)  // chosen (step 22)
    }()
    /// The opening, in degrees, centered on the direction from d to e.
    public static let dSpacerOpening = 100.0  // chosen (step 22)
    /// The spacer's ends, degrees clockwise from 12 seen from the front, the opening between them.
    public static var dSpacerArc: (from: Double, to: Double) {
        let d = BackLayout.axis("d").position, e = BackLayout.axis("e").position
        let towardsE = atan2(e.x - d.x, e.y - d.y) * 180 / .pi
        return (towardsE + dSpacerOpening / 2, towardsE + 360 - dSpacerOpening / 2)
    }
    /// From the Main Plate's back face to d2's front face.
    public static var dSpacerSpan: ClosedRange<Double> {
        let d2 = GearSpec.back("d2")!
        return (BackLayout.middle(of: "d2") + d2.thickness / 2)...BackLayout.mainPlateBack
    }
}
