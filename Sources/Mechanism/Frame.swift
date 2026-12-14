#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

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

    /// The Main Plate's lower end, below b's axis: the original end edge survives in Fragment A
    /// [W2006 pp.324–325], and Price put it "about 104.0 mm below the level of the main Axis B"
    /// [P1974 p.20]; drawn where the CT shows it.
    public static let mainPlateBottom = -95.0  // measured on the CT (ours) [PAK2018] (step 51); [P1974 p.20] about 104 mm; original end seen [W2006 pp.324–325]
    /// The Main Plate's upper end: no source gives it, so it mirrors the lower end. That leaves
    /// arbor p (y 79.07) about the 15.5 mm margin the CT shows below g, and keeps the plate "much
    /// shorter than the back dial plate" [P1974 p.20] but longer than the front dial.
    public static let mainPlateTop = 95.0  // chosen: mirrors the CT's lower end; leaves arbor p (y 79.07) about the 15.5 mm margin the CT shows below g; [P1974 p.20] the plate "much shorter than the back dial plate" but longer than the front dial

    /// The Main Plate: a rectangle 158 mm wide, centered on the line b–n–g as the back plate is,
    /// and 190 mm tall, centered on b's axis (recommended, owner OK'd, 2026-12-12). It carries
    /// every back arbor's bearing; a gear may overhang its edge (h1 does, below; owner,
    /// 2026-12-12).
    public static let mainPlate: (minX: Double, maxX: Double, minY: Double, maxY: Double) = (
        -mainPlateWidth / 2, mainPlateWidth / 2, mainPlateBottom, mainPlateTop)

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

    /// A bracket riveted to the Main Plate's front face outside b1's teeth, "shaped like an h"
    /// [P1974 p.28]: a foot lying on the plate, along the radius, an upright at its inner end
    /// standing beside b1's teeth, and a lip on the upright's top reaching in over b1's teeth,
    /// holding b1 down. Its foot and rivets as Fragment A's CT has them (step 51,
    /// docs/research.md, "The CT checks"; until step 52 a plain block with a lip, chosen).
    public struct Bracket: Sendable, Equatable {
        public let name: String
        /// Degrees clockwise from 12 o'clock, seen from the front: the bracket's middle.
        public let direction: Double
        /// How far out from b1's center the foot ends.
        public let footOuter: Double
        /// The rivets through the foot, on its center line: each one's distance from b1's center.
        public let rivets: [Double]
    }

    /// The four brackets, by their directions on Fragment A's CT (± 1.5°): upper left, right
    /// above a1, right below it, lower left. Each foot's outer end and its rivets as read on the
    /// CT (the dense metal's end where the crust runs on); the one at 66.5° shows one rivet, its
    /// second hole not seen. The lower left bracket's upright and lip are lost, drawn as the others'.
    public static let brackets: [Bracket] = [
        Bracket(name: "b1 bracket 1", direction: 303.5, footOuter: 76.4, rivets: [68.6, 73.6]),
        Bracket(name: "b1 bracket 2", direction: 66.5, footOuter: 72.4, rivets: [69.2]),
        Bracket(name: "b1 bracket 3", direction: 116.0, footOuter: 81.0, rivets: [73.6, 77.2]),
        Bracket(name: "b1 bracket 4", direction: 234.0, footOuter: 78.0, rivets: [68.4, 74.4]),
    ]  // directions measured on the CT [PAK2018] (step 33); feet and rivets (step 51)

    /// Across the bracket (tangential): 6.0 to 6.8 mm across the metal core on the CT.
    public static let bracketWidth = 6.0  // measured on the CT [PAK2018] (step 51): 6.0–6.8
    /// The upright, out from b1's center: from 0.4 mm outside b1's tooth tips, 1.8 mm thick, so
    /// each rivet, at its place on the CT, clears it. On the CT the uprights' inner faces are
    /// 63.9 to 65.0 mm from b, inside b1's tips where b1's own center has shifted 0.7 mm, and
    /// they are 2.3 to 5.4 mm thick; drawn outside the tips, a thicker upright would cover the
    /// nearest rivets (68.4 and 68.6 mm out).
    public static let upright = (GearSpec.b1.tipRadius + 0.4)...(GearSpec.b1.tipRadius + 2.2)  // chosen to fit the CT's [PAK2018] rivets (step 52)
    /// The foot's top above the Main Plate's front face: 4.0 to 4.4 mm on the CT.
    public static let footHeight = 4.2  // measured on the CT [PAK2018] (step 51)
    /// The rivets: 1.8 to 3.0 mm across on the CT, drawn 2.0 so the nearest clear the upright;
    /// each head stands this far above the foot.
    public static let rivetDiameter = 2.0  // within the CT's [PAK2018] 1.8–3.0 (step 51)
    public static let rivetHead = 0.1      // chosen (step 52)
    /// The lip over b1's teeth reaches in to 0.4 mm outside b1's root circle, so it holds the teeth
    /// down and passes over the long pillars, whose outer faces are flush with that circle
    /// (`FrontLayout.longPillars`), and over a1's tips (`Crank.tipsOut`). On the CT the lips
    /// reach in to 59.8 to 62.6 mm, over b1's rim, where the pillars standing on b1 would strike
    /// them as b1 turns: not drawn so (recommended, owner OK'd, 2026-12-12).
    public static let lipInner = GearSpec.b1.rootRadius + 0.4  // chosen (step 22)
    public static let lipThickness = 1.4  // measured on the CT [PAK2018] (step 51): 1.2–1.7

    /// The foot's span front to back: on the Main Plate's front face.
    public static var footSpan: ClosedRange<Double> { BackLayout.mainPlateFront...(BackLayout.mainPlateFront + footHeight) }
    /// The upright's span: from the Main Plate's front face to the lip's front.
    public static var uprightSpan: ClosedRange<Double> { BackLayout.mainPlateFront...(FrontGearLayout.b1Front + lipThickness) }
    /// The lip's span: on b1's front face.
    public static var lipSpan: ClosedRange<Double> { FrontGearLayout.b1Front...(FrontGearLayout.b1Front + lipThickness) }
    /// A rivet's span: through the foot, its head on the foot's top.
    public static var rivetSpan: ClosedRange<Double> { BackLayout.mainPlateFront...(footSpan.upperBound + rivetHead) }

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
    /// Fig. S16c]: a flat ring under d2, open towards e, where e1 turns close to it. As Fragment
    /// A's CT has it (step 51, docs/research.md, "The CT checks"): its edges are circles 16.5 and
    /// 24.9 mm round a center of its own, 2.9 mm from d towards 240°, and it is open 141°, the
    /// opening's middle within 4° of the direction to e (until step 52 a ring 24.6 to 27.6 mm
    /// round d, open 100°, chosen).
    public static var dSpacerCenter: PlanePoint {
        BackLayout.axis("d").position.moved(2.9, clockwiseFromTwelve: 240)  // measured on the CT [PAK2018] (step 51)
    }
    public static let dSpacerRadii: ClosedRange<Double> = 16.5...24.9  // measured on the CT [PAK2018] (step 51)
    /// The opening, in degrees round the spacer's own center, centered on the direction to e.
    public static let dSpacerOpening = 141.0  // measured on the CT [PAK2018] (step 51): 141 ± 3
    /// The spacer's ends, degrees clockwise from 12 seen from the front round its own center,
    /// the opening between them.
    public static var dSpacerArc: (from: Double, to: Double) {
        let c = dSpacerCenter, e = BackLayout.axis("e").position
        let towardsE = atan2(e.x - c.x, e.y - c.y) * 180 / .pi
        return (towardsE + dSpacerOpening / 2, towardsE + 360 - dSpacerOpening / 2)
    }
    /// From the Main Plate's back face to d2's front face.
    public static var dSpacerSpan: ClosedRange<Double> {
        let d2 = GearSpec.back("d2")!
        return (BackLayout.middle(of: "d2") + d2.thickness / 2)...BackLayout.mainPlateBack
    }
}
