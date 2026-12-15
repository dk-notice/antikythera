#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif


/// The input: the crown gear a1, on an axle out of the box's right side, turned by hand, driving
/// b1's 223 teeth [F2021-SI Table S8; F2006-SN Notes 3]. The axle came out "through the right
/// side as seen from the front" [J2017 p.54], and one clockwise turn of it, seen from that side,
/// takes the date forward about 78 days [J2017 p.54]: 48/223 of b1's 365¼-day turn.
///
/// What was on the axle's end is not known: only "the keyway for the input remains" [FJ2012 §1.4.1].
/// Jones thinks a simple knob more likely than a crank handle, "though cranks are not known to
/// have been in use in ancient Greco-Roman machines" [J2017 p.54], so a knob is drawn, marked
/// hypothetical. The parts are still called "the crank", as the papers speak of cranking the
/// mechanism.
///
/// a1's axis is horizontal, along the line from b1's center to 3 o'clock, in front of b1: Fragment A
/// shows it beside b1's pillars, one of them corroded onto it [FJ2012 §2.7; F2021-SI Fig. S10–S11],
/// and Freeth's reconstruction draws it there [FJ2012 Fig. 23]. Its teeth face b1's center and
/// meet b1's teeth at 3 o'clock, at b1's middle plane.
public enum Crank {
    /// a1: 48 teeth [F2021-SI Table S8], 13.6 ± 0.2 mm from the axis to the tips [F2006-SN Notes
    /// 3], taken at 13.8, the top of that range, so its teeth come closest to b1's spacing. It is a
    /// crown gear: the teeth stand up from its face, so `tipRadius` is the toothed band's outer
    /// edge and `rootRadius` its inner one. The tooth depth is b1's (module 0.578), so the teeth
    /// match b1's in size. On the band's middle circle (13.4 mm) a1's teeth are 1.75 mm apart
    /// against b1's 1.81 mm, a 3% mismatch, within the 1.0–7.6% (mean 3.7%) the 2021 authors
    /// find between meshing gears [F2021-SI Table S8]; the CT measures a1's pits, as its tips are worn
    /// [F2006-SN Notes 3].
    ///
    /// Its body is a block, not a disc: "a cylindrical block of radius 13.9 mm and thickness
    /// 7.0 mm, but the teeth project out an additional 2.1 mm beyond the inner face of the
    /// block", made as "a cylindrical block with a strip soldered round it to form a band in
    /// which the gear teeth could be cut" [P1974 p.27] (step 46). `thickness` is the block's.
    public static let a1 = GearSpec(
        label: "a1", teeth: 48, module: GearSpec.b1.module,       // [F2021-SI Table S8]; module chosen: b1's
        pitchRadius: 13.8 - faceWidth / 2, tipRadius: 13.8,       // [F2006-SN Notes 3]: 13.6 ± 0.2
        rootRadius: 13.8 - faceWidth, thickness: 7.0)             // thickness [P1974 p.27], pre-CT
    /// The toothed band's width, from the tips' circle inwards: narrow, as the band's inner edge
    /// is where a1's teeth stand closest together.
    public static let faceWidth = 0.8  // chosen: not published (step 8c)
    /// How far the band stands beyond the block's inner face, to the teeth's tips.
    public static let bandHeight = 2.1  // [P1974 p.27], pre-CT
    /// The hole through a1 on its axis, "a rectangular hole", "so that an axle could be fitted
    /// without turning" [P1974 p.27]: "the keyway for the input" [FJ2012 §1.4.1]. On Fragment
    /// A's CT it is 6.0 ± 0.15 by 9.0 ± 0.3 mm, where Price, measuring its mouth, has 5.6 by 7.4;
    /// the CT's size is drawn (owner, 2026-12-12; docs/research.md, "The fittings on the CT").
    /// Its long side lies along the plates' normal as a1 now lies in the fragment, which says
    /// nothing of how it lay at any moment: here it lies along tooth 0.
    public static let socket = (short: 6.0, long: 9.0)  // measured on the CT (ours, step 46)

    /// Turns of a1 for one turn of b1: 223/48, as their teeth mesh.
    public static let turnsPerB1Turn = Fraction(223, 48)  // [F2021-SI Table S8]
    /// Days for one turn of the crank: 48/223 of b1's 365¼ days, about 78.62.
    public static let daysPerTurn = MainDrive.daysPerTurn / turnsPerB1Turn

    /// Where a1 stands when b1 stands as in Fragment A: chosen so that a tooth tip of a1 meets a
    /// gap of b1 at 3 o'clock. b1's tips are 1/223 of a turn apart from 12 o'clock
    /// (`GearShape`), so at 3 o'clock, 55¾ teeth round, b1 shows a gap when its own turn puts
    /// 223 × (¼ − turns) a half from a whole number; a1's tip 0 starts at the top of its band,
    /// tip 24 at the bottom where the teeth meet. Both move a tooth on per tooth, so they stay
    /// meshed: −1/192 of a turn (a quarter tooth back) sets them so.
    static let turnsAtFragmentA = Fraction(-1, 192)  // chosen: meshes the teeth (step 8c)

    /// a1's turns, clockwise seen from the right, exactly: b1's turns from Fragment A's position
    /// (`MainDrive.turnsAtEpoch` plus the turns since the epoch) times 223/48, plus where it stands
    /// then.
    public static func turns(at moment: Moment) -> Fraction {
        (MainDrive.turnsAtEpoch + MainDrive.turns(at: moment)) * turnsPerB1Turn + turnsAtFragmentA
    }

    /// Turns of the crank since the epoch: how many times someone turned it to get here.
    public static func turnsSinceEpoch(at moment: Moment) -> Fraction {
        MainDrive.turns(at: moment) * turnsPerB1Turn
    }

    /// a1's angle at `moment`, radians clockwise seen from the right, in 0 ..< 2π. The whole turns
    /// are taken off exactly first, as for b1.
    public static func angle(at moment: Moment) -> Double {
        let angle = turns(at: moment).fractionalPart.doubleValue * 2 * .pi
        return angle < 2 * .pi ? angle : 0
    }

    /// The moment after turning the crank `turns` times from `moment` (negative: backwards): the
    /// days the turns make, rounded to the nearest `momentGrid`th of a day, added to the moment.
    /// Only the shift is rounded, whose numbers stay small; rounding the sum would multiply an
    /// odd sum's large numerator by the grid and overflow.
    public static func moment(_ moment: Moment, turnedBy turns: Fraction) -> Moment {
        let steps = (turns * daysPerTurn * Fraction(momentGrid) + Fraction(1, 2)).floor
        return moment.adding(days: Fraction(steps, momentGrid))
    }

    /// The most turns one move of the crank takes either way, about 21,500 years: far enough for
    /// any date shown, short of the 128-bit arithmetic's limits.
    public static let maximumTurns = Fraction(100_000)  // chosen: not published

    /// The grid a crank's shift is rounded to: a millisecond (the grid a run's moments are on),
    /// split again by 223, the denominator of `daysPerTurn`. Whole and quarter turns, decimals to
    /// five places and the knob's 720ths land on it exactly, and every date, run and crank leaves
    /// the moment on it. Without it an odd fraction (`crank 1/99999989`) carries its denominator
    /// into the moment, and the gear trains' 128-bit fractions overflow and trap; repeated, such
    /// denominators multiply. Found in the batch-end review (step 9b).
    public static let momentGrid: Int128 = 86_400_000 * 223  // chosen: not published (step 9b)

    // MARK: Where the parts are

    /// How far a1's tooth tips stand from b1's axis: 0.2 mm outside b1's root circle, so a long
    /// pillar's outer face, flush with that circle (`FrontLayout.longPillars`), passes them.
    public static let tipsOut = GearSpec.b1.rootRadius + 0.2  // chosen: not published (step 8c)
    /// The block's middle: straight out from b1's center towards 3 o'clock, as far as the tips'
    /// plane, the band's height and half the block; and in front of b1's middle by the band's
    /// middle radius, so the teeth meet at b1's middle plane.
    public static var a1Center: (out: Double, front: Double) {
        (tipsOut + bandHeight + a1.thickness / 2, a1.pitchRadius)
    }
    /// The axle: a rectangular end filling a1's socket, from the block's inner face to its
    /// outer one (`socketSpan`), then round from a1's outer face out through its hole in the
    /// case's right wall (`Case.crankHole`, step 23a) to the knob outside it.
    public static var socketSpan: ClosedRange<Double> {
        (a1Center.out - a1.thickness / 2)...(a1Center.out + a1.thickness / 2)
    }
    /// Its round part is lost. It is as wide as the socket's diagonal, 10.8 mm: a round shaft
    /// filed down to the rectangle, as the fixed pipe's squared end is filed from its round
    /// (8.7 mm across, the square's diagonal 8.5: `FrontGearLayout.fixedPipeRadius`). Price reasoned
    /// the same way from his smaller hole: "such an axle would necessarily have a diameter
    /// greater than 9.3 mm" [P1974 p.27] (recommended, owner OK'd, 2026-12-12).
    public static let axleRadius = (socket.short * socket.short + socket.long * socket.long).squareRoot() / 2  // chosen (step 46)
    /// It runs out through the wall into the knob's neck, far enough for the knob's pin to pass
    /// through it.
    public static var axleSpan: ClosedRange<Double> {
        (a1Center.out + a1.thickness / 2)...(knobInnerFace + knobPinFromFace + 2.0)  // chosen: not published (step 48)
    }

    // MARK: The knob

    /// The knob on the axle's end. Hypothetical: nothing of it survives, and no paper gives it a
    /// shape or a size; most authors expect a knob rather than a crank [J2017 p.54; W2005c].
    /// Designed here (owner, 2026-12-12, step 48): fixed on the axle by a pin through its neck, and
    /// big enough to grasp with the whole hand, for the strength to turn the packed gearing and
    /// the control to stop on a date (a day is 4.6° of the knob). Turned on a lathe, wood by
    /// default, bronze as a setting (`ReconstructionOptions.KnobMaterial`).
    ///
    /// Its profile, from the wall outwards: a neck round the axle, then a bulb, an ellipse whose
    /// half towards the wall is longer than its outer half, so it swells from the neck and is
    /// rounded off at the end.
    public static var knobInnerFace: Double { Case.outside.maxX + 1.0 }    // chosen: 1 mm clear of the wall (step 48)
    public static let knobNeckRadius = 9.0                                 // chosen: not published (step 48)
    public static let knobRadius = 20.0                                    // chosen: 40 mm, a whole hand's grasp (step 48)
    /// The bulb's widest point, and its half-lengths towards the wall and outwards.
    public static let knobBulbFromFace = 19.0, knobBulbInner = 13.0, knobBulbOuter = 10.0  // chosen (step 48)
    public static var knobLength: Double { knobBulbFromFace + knobBulbOuter }
    /// Where the bulb's inner half meets the neck: the ellipse at the neck's radius.
    public static var knobNeckLength: Double {
        let across = knobNeckRadius / knobRadius
        return knobBulbFromFace - knobBulbInner * (1 - across * across).squareRoot()
    }
    /// The bulb is fluted (owner, 2026-12-12, step 48): grooves carved down it after turning, as
    /// Hellenistic bronze lampstands' shafts and columns were fluted, which give the fingers
    /// purchase and, radiating on its end, show the knob's turn from every side. They fade in from
    /// the neck to the widest point and out towards the end, leaving its middle smooth.
    public static let knobFlutes = 14, knobFluteDepth = 1.2  // chosen (step 48)
    /// How deep the flutes are cut at each point of `knobProfile`, 0 to 1: none on the neck,
    /// growing to full at the widest point, full for 4 mm beyond it, then gone 2 mm before the end.
    public static var knobFluteWeights: [Double] {
        let start = knobNeckLength + 1.0, full = (knobBulbFromFace, knobBulbFromFace + 4.0), end = knobLength - 2.0  // chosen (step 48)
        return knobProfile.map { p in
            guard p.radius > 0 else { return 0 }
            let w = p.out < full.0 ? (p.out - start) / (full.0 - start) : p.out <= full.1 ? 1 : (end - p.out) / (end - full.1)
            let t = min(1, max(0, w))
            return t * t * (3 - 2 * t)  // eased, so a groove starts and ends smoothly
        }
    }
    /// The pin through the neck and the axle, which fixes the knob on (the mechanism's parts are
    /// pinned throughout: `FragmentD.pinDiameter`, the pillars' pins).
    public static let knobPinFromFace = 3.5, knobPinRadius = 0.8, knobPinProud = 0.6  // chosen (step 48)

    /// The knob's profile for a lathe (`TurnedShape`): radius and distance out from its inner
    /// face, from the axis at the inner face round to the axis at its outer end.
    public static var knobProfile: [(radius: Double, out: Double)] {
        var points: [(radius: Double, out: Double)] = [(0, 0), (knobNeckRadius, 0)]
        let start = asin(knobNeckRadius / knobRadius), steps = 16  // chosen: smooth at the window's sizes (step 48)
        // The inner half: from the neck to the widest point.
        for i in 0...steps {
            let t = start + (Double.pi / 2 - start) * Double(i) / Double(steps)
            points.append((knobRadius * sin(t), knobBulbFromFace - knobBulbInner * cos(t)))
        }
        // The outer half: from the widest point round to the axis.
        for i in 1..<steps {
            let t = Double.pi / 2 * Double(i) / Double(steps)
            points.append((knobRadius * cos(t), knobBulbFromFace + knobBulbOuter * sin(t)))
        }
        return points + [(0, knobLength)]  // exactly on the axis
    }
}
