#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The bridge over pinion d1, in front of the Main Plate (step 47): "the pinion is fixed in place
/// and retained against becoming disengaged by a small displacement by means of a bridge which
/// has been erected on a pair of rectangular supports which flank the small wheel. The top of the
/// bridge is now lacking and only the supports with their wedge and slot fittings remain. The
/// bridge must have had a width of 11.8 mm [...] and its length to the outsides of the
/// rectangular supports is 32.5 mm" [P1974 p.30].
///
/// On Fragment A's CT (ours, step 47: `docs/research.md`, "The bridge over d1 on the CT") both
/// supports stand on the plate's front face either side of d1, 32.7 ± 0.4 mm apart outside and
/// 12.5 and 11.4 mm wide, their sides at 94.9° clockwise from 12 seen from the front, the left
/// one 7.6 mm long and 2.2 mm tall, the right one 9.2 mm long, its front corroded. Each holds a
/// square insert, about 4.3 by 4.4 mm, with a slot about 1 mm square through it across the
/// bridge: the "wedge and slot fittings". Nothing of the top survives.
///
/// So the supports are drawn where the CT has them, at Price's width and length; the top, lost,
/// as a plate over d1 with a leg down onto each insert, its thickness and its gap over d1
/// chosen. The inserts and slots are not drawn apart.
public enum BridgeOverD1 {
    public static let support = "d1 bridge support"
    public static let top = "d1 bridge"

    /// The line along the bridge: degrees clockwise from 12 seen from the front, the supports'
    /// sides on the CT.
    public static let direction = 94.9  // measured on the CT (ours, step 47)
    /// The bridge's middle, from d's axis: along the bridge, and across it (towards 6 o'clock
    /// when the bridge points to 3), half way between the supports' outer faces and between
    /// their sides on the CT.
    public static let middleAlong = 0.45, middleAcross = 0.4  // measured on the CT (ours, step 47)
    /// Its length to the supports' outsides, and its width [P1974 p.30]; the CT has 32.7 ± 0.4
    /// and 11.4 to 12.5.
    public static let length = 32.5, width = 11.8  // [P1974 p.30]
    /// Each support's length along the bridge: the side away from d first.
    public static let supportLengths = (first: 7.6, second: 9.2)  // measured on the CT (ours, step 47)
    /// How far the supports stand in front of the plate (the left one's; the right one's front is
    /// corroded).
    public static let supportHeight = 2.2  // measured on the CT (ours, step 47)
    /// The inserts the top's legs stand on: their middles along the bridge from d's axis, and
    /// their size along and across it.
    public static let insertsAlong = (first: -10.75, second: 11.9)  // measured on the CT (ours, step 47)
    public static let insertSize = (along: 4.3, across: 4.4)       // measured on the CT (ours, step 47)
    /// The lost top: its thickness and how far in front of d1 it passes.
    public static let topThickness = 1.0, topGap = 0.2  // chosen: not published (step 47)

    /// A rectangle in the bridge's own frame (`along` from d's axis along the bridge, `across`
    /// from it), as four corners round in the front view, in millimeters from b.
    public static func footprint(along: ClosedRange<Double>, across: ClosedRange<Double>) -> [PlanePoint] {
        let d = BackLayout.axis("d").position
        let a = direction * .pi / 180
        // Along the bridge is `direction` clockwise from 12; across it, 90° further clockwise.
        // The corners run counterclockwise, as an outline's outer boundary does.
        func point(_ u: Double, _ w: Double) -> PlanePoint {
            PlanePoint(x: d.x + u * sin(a) + w * cos(a), y: d.y + u * cos(a) - w * sin(a))
        }
        return [point(along.lowerBound, across.lowerBound), point(along.lowerBound, across.upperBound),
                point(along.upperBound, across.upperBound), point(along.upperBound, across.lowerBound)]
    }

    /// The bridge's whole span along it, and across it.
    public static var alongSpan: ClosedRange<Double> { (middleAlong - length / 2)...(middleAlong + length / 2) }
    public static var acrossSpan: ClosedRange<Double> { (middleAcross - width / 2)...(middleAcross + width / 2) }
    /// The two supports, along the bridge from d's axis.
    public static var supportSpans: [ClosedRange<Double>] {
        [alongSpan.lowerBound...(alongSpan.lowerBound + supportLengths.first),
         (alongSpan.upperBound - supportLengths.second)...alongSpan.upperBound]
    }
    /// The two inserts, along the bridge, and across it.
    public static var insertSpans: [ClosedRange<Double>] {
        [insertsAlong.first, insertsAlong.second].map { ($0 - insertSize.along / 2)...($0 + insertSize.along / 2) }
    }
    public static var insertAcross: ClosedRange<Double> { (middleAcross - insertSize.across / 2)...(middleAcross + insertSize.across / 2) }

    /// Z values, back first: the supports from the plate's front face; the top a gap in front of
    /// d1; the legs from the supports' fronts to the top.
    public static var supportSpan: ClosedRange<Double> { BackLayout.mainPlateFront...(BackLayout.mainPlateFront + supportHeight) }
    public static var topSpan: ClosedRange<Double> {
        let back = BackLayout.span(of: "d1").upperBound + topGap
        return back...(back + topThickness)
    }
    public static var legSpan: ClosedRange<Double> { supportSpan.upperBound...topSpan.lowerBound }
}
