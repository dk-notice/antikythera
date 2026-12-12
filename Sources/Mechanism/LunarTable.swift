import Foundation

/// The Moon's uneven train on and around the e3/e4 table: e5 (on e2's arbor) turns k1, which rides
/// on the table; a pin on k1 drives k2 through a radial slot (`PinAndSlot`); k2 turns e6, which
/// shares the inner shaft of axis e with e1; e1 turns b3 on b's axis, which carries the Moon to
/// the front [F2006 Fig. 6; F2006-SN pp.20–22]. Where each of these gears stands at a moment, and
/// where k1 and k2 are, since they go round with the table (step 4b).
///
/// Every angle comes from exact turns, the table's (`BackGearing.e3`, through `BackGearAngles`)
/// and the anomaly's (`BackDials.lunarAnomalyTurns`, e3 − e2, which is k1's turn on the table);
/// the pin-and-slot's correction is the only part that is a double from the start. So b3 turns by
/// exactly what `Moon` adds up: e6 = e2 − correction, and b3 = −e6.
public enum LunarTable {
    /// The gears of the uneven train, in the order they drive each other.
    public static let gears = ["k1", "k2", "e6", "e1", "b3"]

    /// The meshes between a gear on the table and one on axis e, driver first. b3 ~ e1 is in
    /// `BackLayout.meshes`, since both its axes are fixed.
    public static let meshes: [(driver: String, driven: String)] = [("e5", "k1"), ("k2", "e6")]

    /// The two gears that ride on the table: k1 beside e5, which drives it, and k2 beside e6,
    /// which it drives [F2008-SI Fig. 14]. Their depths are in `BackLayout.frontFaceDepths`;
    /// they aren't in `BackLayout.layers` because their axes move.
    public static let tableGears = ["k1", "k2"]

    /// How far k1's axis stands from e. k2's axis stands 1.1 mm from k1's [F2006 Fig. 6], and k2
    /// must mesh e6 on axis e, whose pitch radii add up to 26.9 mm (k1 and e5 add up to 25.6 mm).
    /// So k2's axis can be at most k1's distance plus 1.1 mm from e, and only straight out from
    /// k1 does it get that far. 26.0 mm leaves both meshes loose: 0.40 mm more than the pitch
    /// radii for e5 ~ k1, 0.20 mm for k2 ~ e6 (`BackLayout.meshAllowance` is 0.25), well within
    /// how closely F2006 could place these axes on the CT.
    public static let k1Distance = 26.0  // chosen (step 4b; owner, 2026-12-06); 25.9 ± 0.25 on the CT (ours, step 46)
    /// k2's axis: straight out from k1's, away from e (`k1Distance`).
    public static let k2Distance = k1Distance + PinAndSlot.axisOffset.doubleValue  // [F2006 Fig. 6]

    /// The pin on k1's back face: "the circular trace of a pin" [W2005b p.61], no size given.
    public static let pinRadius = 0.5  // chosen: not published (step 4b)
    /// The slot in k2, as distances from k2's axis: the pin runs between 9.6 − 1.1 and
    /// 9.6 + 1.1 mm from it (`PinAndSlot`), and the slot leaves 0.3 mm beyond the pin either end.
    /// Its inner end is cut square, with "clean-cut, parallel sides and a square end". Its outer
    /// end is the inner face of a lost piece: the slot was cut in from the rim and "was
    /// originally closed at the outer end; its present appearance is due to the loss of a small
    /// piece that once closed the end of the slot and included the missing tooth" [W2005b p.61].
    /// So k2 is drawn with the slot open through its rim, one tooth gone, and the closing piece
    /// as a part of its own, reconstructed (`closingPiece`, step 46).
    public static let slot: ClosedRange<Double> = {
        let pin = PinAndSlot.pinDistance.doubleValue, offset = PinAndSlot.axisOffset.doubleValue
        return (pin - offset - pinRadius - 0.3)...(pin + offset + pinRadius + 0.3)  // ends chosen (step 4b)
    }()
    /// The slot's width: 1.8 ± 0.15 mm on Fragment A's CT (ours, step 46), wider than a tooth of
    /// k2 at its root, 2 × 13.1 × sin(180°/50) = 1.645 mm. A slot through the rim no wider than
    /// that takes just one tooth (`GearShape.slotMouth`), so it is drawn at 1.64, the widest that
    /// leaves the neighbors' roots whole, near the CT's lower bound (recommended, owner OK'd,
    /// 2026-12-12; until step 50, 1.6, chosen).
    public static let slotWidth = 1.64  // chosen: the widest k2's tooth root allows, inside the CT's 1.8 ± 0.15 (ours, step 46) (step 50)
    /// The lost piece that closed the slot's outer end, carrying k2's missing tooth [W2005b
    /// p.61].
    public static let closingPiece = "k2 slot closing piece"

    // MARK: The stud k1 and k2 turn on (step 46)

    /// "The two wheels are mounted on a stepped stud, so that they turn about different centres",
    /// "seen only by radiography" [W2005b p.61]: one stud planted in e3, its first step on k1's
    /// axis through k1, its second, smaller, on k2's axis through k2 and on into the bridge.
    /// No source gives the steps' sizes. On Fragment A's CT the stud is 5.4 ± 0.2 mm across in
    /// k1 and 2.6 ± 0.3 in k2, each centered on its gear (step 46), so the smaller stands wholly
    /// on the larger's end, the two axes being 1.1 mm apart.
    public static let stud = "lunar table stud"
    public static let studBaseRadius = 2.7  // measured on the CT (ours, step 46)
    public static let studStepRadius = 1.3  // measured on the CT (ours, step 46)
    /// The stud's two steps, Z values, back first: the base from e3's middle back to k1's back
    /// face, the step on from there through k2 to the bridge's back face.
    public static var studBaseSpan: ClosedRange<Double> { BackLayout.span(of: "k1").lowerBound...BackLayout.middle(of: "e3") }
    public static var studStepSpan: ClosedRange<Double> { bridgeSpan.lowerBound...BackLayout.span(of: "k1").lowerBound }

    // MARK: The block beside k1 (step 47)

    /// On Fragment A's CT a block 13.0 by 9.4 mm and about 1.2 mm thick lies on e3's back face
    /// inside e4's ring, beside k1 at k1's depth: 25.4 mm from e, 54° clockwise from k1's
    /// direction (k1 at 171° from 12, the block at 225°, seen from the front), its long side
    /// 35° anticlockwise from the line out from e. A rectangular peg 3.9 by 2.8 mm passes
    /// through its middle from inside e3 to 1.7 mm behind it, between two slits across the block
    /// (ours, step 46: `docs/research.md`, "The fittings on the CT"). No paper read here
    /// describes it, and what it held is not known: drawn as the CT has it.
    public static let block = "lunar table block"
    public static let blockPeg = "lunar table block peg"
    /// Where the block's middle stands from e, and how far clockwise of k1's direction.
    public static let blockDistance = 25.4, blockDegrees = 225.0 - 171.0         // measured on the CT (ours, step 46)
    /// Its long side, degrees clockwise from the line out from e through its middle.
    public static let blockTurn = -35.0                                           // measured on the CT (ours, step 46)
    public static let blockLength = 13.0, blockWidth = 9.4, blockThickness = 1.2  // measured on the CT (ours, step 46)
    /// The peg: across the block (along the slits), and along it.
    public static let pegAcross = 3.9, pegAlong = 2.8                             // measured on the CT (ours, step 46)
    /// How far the peg stands out behind the block.
    public static let pegBehind = 1.7                                             // measured on the CT (ours, step 46)
    /// The block and its peg, Z values: on e3's back face; the peg from e3's middle.
    public static var blockSpan: ClosedRange<Double> {
        let back = BackLayout.span(of: "e3").lowerBound
        return (back - blockThickness)...back
    }
    public static var pegSpan: ClosedRange<Double> { (blockSpan.lowerBound - pegBehind)...BackLayout.middle(of: "e3") }

    // MARK: What holds the table's parts (step 33)

    /// e3 and e4 are one piece [J2017 p.219]: e4, a toothed ring round e5 and k1, lies on e3's back
    /// face. Over k2 lies a bridge: "part of this survives along with a pierced lug and pin for
    /// attachment to e3" [FJ2012 §2.4.3, Fig. 9]. No paper gives its shape or sizes. On Fragment
    /// A's CT a plate 1.0 ± 0.2 mm thick lies on k2's back face, at least 24 mm long along the
    /// line from e through k and up to 7 mm wide where the fragment breaks, with a thicker lump
    /// at its end towards e; it is too corroded to say more (step 46). Price saw it as "a cap
    /// of radius ca. 9 mm" [P1974 p.35], which the CT does not bear out. So it is drawn as a
    /// strip of the CT's width and thickness a gap behind k2, from past the stud straight out to
    /// a lug standing on e4's rim, 2 mm inside its roots, outside everything that turns on the
    /// table (owner, 2026-12-12). The lug's place and size and the gap are chosen.
    public static let lugDistance = GearSpec.back("e4")!.rootRadius - 2.0  // chosen (step 8e)
    /// The lug, a block: along the bridge (radial) and across it.
    public static let lugLength = 2.0, lugWidth = 2.4  // chosen (step 33)
    /// The farthest the lug and the bridge's end over it reach from e, and the nearest the lug
    /// does: the wider one's corners, and the lug's inner face.
    public static var lugReach: ClosedRange<Double> {
        let far = lugDistance + lugLength / 2, half = max(lugWidth, bridgeWidth) / 2
        return (lugDistance - lugLength / 2)...(far * far + half * half).squareRoot()
    }
    /// k2's back face.
    public static var k2BackFace: Double { BackLayout.span(of: "k2").lowerBound }
    /// The bridge: a strip a gap behind k2. The pin ends at k2's back face, so the strip passes
    /// behind it.
    public static let bridgeGap = 0.2  // chosen (step 8e)
    public static let bridgeThickness = 1.0, bridgeWidth = 7.0  // measured on the CT (ours, step 46)
    public static var bridgeSpan: ClosedRange<Double> {
        (k2BackFace - bridgeGap - bridgeThickness)...(k2BackFace - bridgeGap)
    }
    /// The lug: from the bridge's back forward past k2's edge to e4's back face.
    public static var lugSpan: ClosedRange<Double> {
        bridgeSpan.lowerBound...BackLayout.span(of: "e4").lowerBound
    }
    /// A point on the table, `distance` from e and `degrees` clockwise from k1's direction, at `moment`.
    public static func onTable(_ distance: Double, _ degrees: Double, at moment: Moment) -> PlanePoint {
        BackLayout.axis("e").position.moved(distance, clockwiseFromTwelve: tableAngle(at: moment) * 180 / .pi + degrees)
    }

    // MARK: Where k1 and k2 are

    /// The table's angle: e3's, radians clockwise seen from the front. The stud's base, k1's axis, stands on e3,
    /// a solid disc, straight up from e (12 o'clock) with e3 unturned.
    public static func tableAngle(at moment: Moment) -> Double {
        BackGearAngles.angle(of: "e3", at: moment)
    }

    /// Where a gear's axis is at `moment`: k1 and k2 go round with the table; every other gear's
    /// axis is fixed (`BackLayout.center`).
    public static func center(of gear: String, at moment: Moment) -> PlanePoint {
        let e = BackLayout.axis("e").position
        let degrees = tableAngle(at: moment) * 180 / .pi
        switch gear {
        case "k1": return e.moved(k1Distance, clockwiseFromTwelve: degrees)
        case "k2": return e.moved(k2Distance, clockwiseFromTwelve: degrees)
        default: return BackLayout.center(of: gear)
        }
    }

    // MARK: The pin and the slot

    /// Which way the pin points from k1's axis, radians clockwise seen from the front. At apogee
    /// it points away from k2's axis, where k2 runs slowest (`PinAndSlot.correction`): back
    /// towards e, since k2 stands straight out from k1. From there it turns with the anomaly.
    /// Re-anchored, k1 is put back on e5 a whole number of teeth on, so the anomaly reads the sky's
    /// (`Reanchor.anomalyShift`): `options` carries that.
    public static func pinDirection(at moment: Moment, options: ReconstructionOptions = .standard) -> Double {
        pinDirection(table: tableAngle(at: moment), anomaly: BackDials(at: moment, options: options).lunarAnomalyTurns)
    }

    static func pinDirection(table: Double, anomaly: Fraction) -> Double {
        table + .pi + anomaly.doubleValue * 2 * .pi
    }

    /// Where the pin's center is.
    public static func pin(at moment: Moment, options: ReconstructionOptions = .standard) -> PlanePoint {
        center(of: "k1", at: moment).moved(PinAndSlot.pinDistance.doubleValue,
                                           clockwiseFromTwelve: pinDirection(at: moment, options: options) * 180 / .pi)
    }

    /// Which way k2's slot points from k2's axis: towards the pin, `PinAndSlot.correction` round
    /// from the pin's own direction. Both are measured the same way round from the same apogee
    /// line, and the figure is symmetric about that line, so the correction carries over to
    /// clockwise angles unchanged.
    public static func slotDirection(at moment: Moment, options: ReconstructionOptions = .standard) -> Double {
        slotDirection(table: tableAngle(at: moment), anomaly: BackDials(at: moment, options: options).lunarAnomalyTurns)
    }

    static func slotDirection(table: Double, anomaly: Fraction) -> Double {
        pinDirection(table: table, anomaly: anomaly) + PinAndSlot.correction(anomalyTurns: anomaly)
    }

    // MARK: Each gear's angle

    /// A gear's angle at `moment`: radians clockwise seen from the front, from tooth 0's tip at
    /// 12 o'clock, in 0 ..< 2π. As for the fixed gears (`BackGearAngles`), each gear is fixed at
    /// the angle that sets its teeth in its driver's gaps at the epoch; the meshes are exact
    /// (50 ~ 50, 32 ~ 32, measured on the table for the moving ones), so they stay meshed.
    /// Re-anchored, k1 meshes e5 a whole number of teeth on (`pinDirection`), and the rest follow.
    public static func angle(of gear: String, at moment: Moment, options: ReconstructionOptions = .standard) -> Double {
        let table = tableAngle(at: moment), anomaly = BackDials(at: moment, options: options).lunarAnomalyTurns
        let k2 = slotDirection(table: table, anomaly: anomaly)  // the slot is cut at k2's 12 o'clock
        let raw: Double
        switch gear {
        case "k1": raw = pinDirection(table: table, anomaly: anomaly) - pinOnK1
        case "k2": raw = k2
        case "e6": raw = e6Angle(table: table, k2: k2)
        case "e1": raw = e6Angle(table: table, k2: k2) - start.e6
        case "b3": raw = start.b3 - (e6Angle(table: table, k2: k2) - start.e6)
        default: preconditionFailure("LunarTable: \(gear) isn't in the Moon's uneven train")
        }
        return BackGearAngles.wrapped(raw / (2 * .pi)) * 2 * .pi
    }

    /// e6 against k2, both seen on the table: k2 ~ e6 has equal teeth, so e6 turns on the table
    /// as far as k2 does, the other way. With both angles taken absolutely (the table's turn added
    /// to each), e6 = 2·table − k2 + a constant, set at the epoch.
    static func e6Angle(table: Double, k2: Double) -> Double {
        2 * table - k2 + start.e6Offset
    }

    /// Where the pin sits on k1, as an angle from k1's tooth 0: set so k1's teeth mesh e5's at the
    /// epoch while the pin points at apogee then.
    static let pinOnK1: Double = pinDirection(at: Epoch.moment) - start.k1

    /// The angles fixed at the epoch.
    static let start: (k1: Double, e6: Double, e6Offset: Double, b3: Double) = {
        let epoch = Epoch.moment
        let e = BackLayout.axis("e").position
        let k1 = BackGearAngles.meshingAngle(driven: "k1", driver: "e5",
                                             driverAngle: BackGearAngles.angle(of: "e5", at: epoch),
                                             from: e, to: center(of: "k1", at: epoch))
        let k2 = slotDirection(at: epoch)
        let e6 = BackGearAngles.meshingAngle(driven: "e6", driver: "k2", driverAngle: k2,
                                             from: center(of: "k2", at: epoch), to: e)
        let e6Offset = e6 - 2 * tableAngle(at: epoch) + k2
        // e1 is fixed to e6's arbor at 0 at the epoch; b3 meshes it.
        let b3 = BackGearAngles.meshingAngle(driven: "b3", driver: "e1", driverAngle: 0,
                                             from: e, to: BackLayout.axis("b").position)
        return (k1, e6, e6Offset, b3)
    }()
}
