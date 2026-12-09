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

    /// The layers k1 and k2 turn in, counted as `BackLayout.layers` counts them: k1 beside e5,
    /// which drives it, and k2 beside e6, which it drives [F2008-SI Fig. 14]. They aren't in
    /// `BackLayout.layers` because their axes move.
    public static let layers = ["k1": 6, "k2": 7]  // [F2008-SI Fig. 14]

    /// How far k1's axis stands from e. k2's axis stands 1.1 mm from k1's [F2006 Fig. 6], and k2
    /// must mesh e6 on axis e, whose pitch radii add up to 26.9 mm (k1 and e5 add up to 25.6 mm).
    /// So k2's axis can be at most k1's distance plus 1.1 mm from e, and only straight out from
    /// k1 does it get that far. 26.0 mm leaves both meshes loose: 0.40 mm more than the pitch
    /// radii for e5 ~ k1, 0.20 mm for k2 ~ e6 (`BackLayout.meshAllowance` is 0.25), well within
    /// how closely F2006 could place these axes on the CT.
    public static let k1Distance = 26.0  // chosen: not published (step 4b)
    /// k2's axis: straight out from k1's, away from e (`k1Distance`).
    public static let k2Distance = k1Distance + PinAndSlot.axisOffset.doubleValue  // [F2006 Fig. 6]

    /// The pin on k1's back face.
    public static let pinRadius = 0.5  // chosen: not published (step 4b)
    /// The slot in k2, as distances from k2's axis: the pin runs between 9.6 − 1.1 and
    /// 9.6 + 1.1 mm from it (`PinAndSlot`), and the slot leaves 0.3 mm beyond the pin either end.
    public static let slot: ClosedRange<Double> = {
        let pin = PinAndSlot.pinDistance.doubleValue, offset = PinAndSlot.axisOffset.doubleValue
        return (pin - offset - pinRadius - 0.3)...(pin + offset + pinRadius + 0.3)  // ends chosen (step 4b)
    }()
    /// The slot's width: the pin's, plus 0.3 mm either side, so the pin can be seen in it.
    public static let slotWidth = 2 * pinRadius + 0.6  // chosen: not published (step 4b)

    // MARK: What holds the table's parts (step 8e)

    /// e4 is a toothed ring round e5 and k1, held to e3 in front of it; k2's axle needs a bearing
    /// behind k2. No paper shows either fitting, so both are our interpretation, every size chosen
    /// (step 8e). Both are fixed at the middle of e4's 4 mm rim (`SpokeLayout.back`), outside
    /// everything that turns on the table.
    public static let fixingDistance = GearSpec.back("e4")!.rootRadius - 2.0  // chosen (step 8e)
    public static let postRadius = 0.6  // chosen (step 8e)
    /// e4's four posts across the gap to e3's back face, evenly round, on the table: degrees
    /// clockwise from k1's spoke.
    public static let e4PostDirections = [45.0, 135, 225, 315]  // chosen (step 8e)
    public static var e4PostSpan: ClosedRange<Double> { frontFace(of: "e4")...backFace(of: "e3") }
    /// A fixed-axis gear's front and back faces, round its layer's middle.
    static func frontFace(of gear: String) -> Double { BackLayout.middle(of: gear) + GearSpec.back(gear)!.thickness / 2 }
    static func backFace(of gear: String) -> Double { BackLayout.middle(of: gear) - GearSpec.back(gear)!.thickness / 2 }
    /// k2's back face, at its layer's middle.
    public static var k2BackFace: Double { BackLayout.layerMiddles[layers["k2"]!] - GearSpec.back("k2")!.thickness / 2 }
    /// k2's bracket: a strip a gap behind k2, from k2's axle straight out to the fixing distance,
    /// then a post forward past k2's edge to e4's back face. The pin ends at k2's back face, so the
    /// strip passes behind it.
    public static let bracketGap = 0.2, bracketThickness = 0.5, bracketWidth = 2.4  // chosen (step 8e)
    public static var bracketSpan: ClosedRange<Double> {
        (k2BackFace - bracketGap - bracketThickness)...(k2BackFace - bracketGap)
    }
    public static var bracketPostSpan: ClosedRange<Double> {
        bracketSpan.lowerBound...backFace(of: "e4")
    }
    /// A point on the table, `distance` from e and `degrees` clockwise from k1's spoke, at `moment`.
    public static func onTable(_ distance: Double, _ degrees: Double, at moment: Moment) -> PlanePoint {
        BackLayout.axis("e").position.moved(distance, clockwiseFromTwelve: tableAngle(at: moment) * 180 / .pi + degrees)
    }

    // MARK: Where k1 and k2 are

    /// The table's angle: e3's, radians clockwise seen from the front. k1 sits on e3's first
    /// spoke, which points to 12 o'clock with e3 unturned (`GearSpec.firstSpoke` is 0).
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
