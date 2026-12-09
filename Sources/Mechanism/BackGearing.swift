/// One arbor (an axle and the gears fixed to it) of the gearing behind b1, with its rate: exact
/// turns per turn of b1, clockwise seen from the front positive [F2021-SI §4.1.2].
public struct Arbor: Sendable, Equatable {
    /// Named after its first gear, in the 2021 labels [F2021-SI Table S8]; the Callippic output
    /// arbor is "callippic" and its gear "Callippic 60", never "q1", which names a real surviving gear (docs/research.md,
    /// "Pitfalls for the code").
    public let name: String
    /// The gears on it, labelled; a hypothetical gear (no physical evidence) ends in "*".
    public let gears: [String]
    /// Turns per turn of b1. Since b1 turns once per 365¼ days, also turns per (mechanism) year.
    public let rate: Fraction

    /// Whether any gear on it is hypothetical.
    public var isHypothetical: Bool { gears.contains { $0.hasSuffix("*") } }

    /// The gears' labels without the "*" ("n1"), as `GearSpec` and the scene name them.
    public var labels: [String] { gears.map { $0.filter { $0 != "*" } } }

    /// Turns since the epoch, exactly; negative before it. Every arbor starts from 0 at the
    /// epoch (chosen: not published, step 2a). Where each gear is fixed on it, so the teeth mesh,
    /// is `BackGearAngles`' business (step 4a); where a pointer starts on its dial is `BackDials'`.
    public func turns(at moment: Moment) -> Fraction {
        rate * MainDrive.turns(at: moment)
    }
}

/// The gearing behind b1 that drives the back dials and feeds the Moon, as exact fractions.
/// Trains and tooth counts as in docs/research.md, "Back trains and the Moon": surviving gears
/// [F2021-SI Table S8], hypothetical ones (*) from the 2008 gearing diagram [F2008-SI Fig. 14].
///
/// Each mesh reverses the direction and scales by driver teeth over driven teeth; gears on one
/// arbor turn together. The Moon's own arbors (k, e6/e1, b3) turn unevenly, so they are not
/// listed here: their effect on the Moon is `PinAndSlot` and `Moon`.
public enum BackGearing {
    /// One gear of `driver` teeth turning `driven` teeth: the driven gear turns the other way.
    static func mesh(_ driver: Int, _ driven: Int) -> Fraction {
        Fraction(-Int128(driver), Int128(driven))
    }

    /// The main drive arbor: b1, turned by the crank, and b2 behind it.
    public static let b = Arbor(name: "b", gears: ["b1", "b2"], rate: Fraction(1))

    // The Moon's input: b2 64 ~ c1 38; c2 48 ~ d1 24; d2 127 ~ e2 32 [F2021-SI Table S8].
    public static let c = Arbor(name: "c", gears: ["c1", "c2"], rate: b.rate * mesh(64, 38))
    public static let d = Arbor(name: "d", gears: ["d1", "d2"], rate: c.rate * mesh(48, 24))
    /// e2 and e5 on one arbor at the center of the e3/e4 table: the sidereal Moon's input to the
    /// pin-and-slot, −254/19 turns a year (254 sidereal months in 19 years) [F2006].
    public static let e2 = Arbor(name: "e2", gears: ["e2", "e5"], rate: d.rate * mesh(127, 32))

    // The Metonic train: b2 64 ~ l1 38; l2 53 ~ m1 96; m2 15 ~ n1 53* [F2021-SI Table S8; F2008-SI Fig. 14].
    public static let l = Arbor(name: "l", gears: ["l1", "l2"], rate: b.rate * mesh(64, 38))
    public static let m = Arbor(name: "m", gears: ["m1", "m2", "m3*"], rate: l.rate * mesh(53, 96))
    /// The Metonic pointer's arbor: 5 turns of the spiral in 19 years.
    public static let n = Arbor(name: "n", gears: ["n1*", "n2*", "n3*"], rate: m.rate * mesh(15, 53))
    /// The Olympiad pointer's arbor: n3 57* ~ o1 60, a quarter turn a year [F2008-SI p.22].
    public static let o = Arbor(name: "o", gears: ["o1"], rate: n.rate * mesh(57, 60))
    /// n2 15* ~ p1 60*, toward the Callippic dial [F2008-SI Fig. 14].
    public static let p = Arbor(name: "p", gears: ["p1*", "p2*"], rate: n.rate * mesh(15, 60))
    /// The Callippic pointer's arbor: p2 12* ~ a 60-tooth gear*, one turn in 76 years. Wholly
    /// hypothetical: no trace of the dial's gearing survives [F2021-SI p.2].
    public static let callippic = Arbor(name: "callippic", gears: ["Callippic 60*"], rate: p.rate * mesh(12, 60))

    // The Saros train: m3 27* ~ e3 223; e4 188 ~ f1 53; f2 30 ~ g1 54 [F2021-SI Table S8; F2008-SI Fig. 14].
    /// The e3/e4 table, which carries the lunar pin-and-slot: its turning moves the Moon's line
    /// of apsides round, once in about 8.88 years by its rate.
    public static let e3 = Arbor(name: "e3", gears: ["e3", "e4"], rate: m.rate * mesh(27, 223))
    public static let f = Arbor(name: "f", gears: ["f1", "f2"], rate: e3.rate * mesh(188, 53))
    /// The Saros pointer's arbor: 4 turns of the spiral in 223 synodic months.
    public static let g = Arbor(name: "g", gears: ["g1", "g2"], rate: f.rate * mesh(30, 54))
    // The Exeligmos train: g2 20 ~ h1 60; h2 15 ~ i1 60 [F2021-SI Table S8].
    public static let h = Arbor(name: "h", gears: ["h1", "h2"], rate: g.rate * mesh(20, 60))
    /// The Exeligmos pointer's arbor: one turn in three Saros cycles.
    public static let i = Arbor(name: "i", gears: ["i1"], rate: h.rate * mesh(15, 60))

    /// Every arbor above, driver before driven.
    public static let all: [Arbor] = [b, c, d, e2, l, m, n, o, p, callippic, e3, f, g, h, i]
}
