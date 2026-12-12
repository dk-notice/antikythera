/// Every choice of reconstruction a user can switch, as one value passed into Mechanism with the
/// moment; Mechanism never reads a setting any other way (CLAUDE.md, "Reconstruction options are
/// data").
///
/// The defaults are "pure 2021", the model of Freeth et al. 2021 and its supplement [F2021,
/// F2021-SI] (owner, 2026-12-08): every other choice is an alternative to it.
public struct ReconstructionOptions: Sendable, Equatable {
    /// How the spiral pointers get back from the outer end of their slot to the inner end.
    public enum PointerReset: Sendable, Equatable {
        /// The follower jumps back by itself when a cycle ends (the default).
        case automatic
        /// As on the original: at the end of its slot the follower stops, and the pointer with it,
        /// until someone lifts it back to the inner end [ASCE2014 §2.1]. `lastReset` is the moment
        /// that was last done: each spiral pointer runs freely through the cycle running then,
        /// and stops at the slot's outer end after it, or at its inner end before it.
        case manual(lastReset: Moment)
    }

    public var pointerReset: PointerReset

    /// Which calendar the front ring carries.
    public enum CalendarRingKind: Sendable, Equatable {
        /// The 2021 model: the Egyptian civil year, 365 days and holes, read by the Date pointer
        /// (`CalendarRing`) (the default).
        case egyptian365
        /// Budiselic et al.'s lunar calendar, 354 days and holes, read by their hypothetical
        /// lunar-day pointer (`LunarRing`) [BTDR2020], supported by later hole counts [WB2024]: a
        /// correction to the 2021 model's ring.
        case lunar354
    }

    public var calendarRing: CalendarRingKind

    /// How the calendar ring is reset by hand or by itself: on the 365 ring, the extra day every
    /// fourth year (`CalendarRing`); on the 354 ring, the month turned at each intercalation
    /// (`LunarRing`).
    public enum LeapStep: Sendable, Equatable {
        /// The ring steps back one hole by itself when each step falls due, or the lunar ring
        /// turns a month at each intercalation (the default).
        case automatic
        /// As on the original: someone lifts the ring and moves it back a hole. `lastStep` is the
        /// moment the ring was last set right: it stays where it was then, so the Date pointer
        /// falls behind the Egyptian date by a day for every step since (`CalendarRing.stepsDue`),
        /// or the lunar ring a month for every intercalation since (`LunarRing.intercalationsDue`).
        case manual(lastStep: Moment)
    }

    public var leapStep: LeapStep

    /// What turns the Moon's phase sphere (`Moon.phase`).
    public enum MoonPhase: Sendable, Equatable {
        /// The 2021 model: a two-gear differential takes the mean Sun from the Moon, so the sphere
        /// turns with the elongation [F2021-SI §6.2.4] (the default).
        case differential
        /// Carman & Di Cocco's pin-and-slot between the differential and the sphere [CDC2016 §3]:
        /// the sphere shows the half moon where Aristarchus put it, before first quarter and after
        /// last quarter, by an amount set by how many times farther the Sun is than the Moon
        /// (`sunDistanceInMoonDistances`; Aristarchus: 19).
        case carmanDiCocco(sunDistanceInMoonDistances: Fraction)
    }

    public var moonPhase: MoonPhase

    /// Aristarchus's Earth–Sun distance in Earth–Moon distances: 19, the middle of his bounds 18
    /// to 20, which follow from his half moon 3° short of quadrature [CDC2016 §3] (the default
    /// agreed with the owner, 2026-12-06).
    public static let aristarchusDistanceRatio = Fraction(19)  // [CDC2016 §3]
    /// The Sun distances the setting takes, in Moon distances: whole numbers, the Sun farther
    /// than the Moon (step 6a). The drawn slot is cut for the nearest (`MoonPhaseAnomaly.slot`).
    public static let sunDistanceRange = 2...1000
    /// The range as the window and the commands say it: "2 to 1000".
    public static var sunDistanceRangeText: String { "\(sunDistanceRange.lowerBound) to \(sunDistanceRange.upperBound)" }

    /// How the planets' pin gears were set at the epoch (`Planet.Calibration`).
    public enum PlanetCalibration: Sendable, Equatable {
        /// As on the original: the pin gear goes back where its teeth mesh, so its phase is set
        /// to the nearest whole tooth [FJ2012 §3.9]; one of its own teeth here (chosen, step 7a) (the
        /// default, owner, 2026-12-06). [F2021] says only that each planet was set to the sky on a
        /// chosen date; whole teeth are what its gearing allows, so this is pure 2021 (owner,
        /// 2026-12-08).
        case wholeTooth
        /// The pin gear set exactly to the planet's phase: an idealization, not 2021 (owner,
        /// 2026-12-08).
        case exact
    }

    public var planetCalibration: PlanetCalibration

    /// Whether the Dragon Hand is fitted: the 2021 model's hypothetical pointer for the Moon's
    /// nodes, which its authors added as "an option" [F2021-SI §6.2.5] (`DragonHand`). On by
    /// default, as the 2021 model is drawn and built with it [F2021 Fig. 5b; F2021-SI §6.2.3]
    /// (owner, 2026-12-08); off is the alternative.
    public var dragonHand: Bool

    /// How the Moon phase cylinder carries its phase sphere (`FrontDialLayout`, "The Moon phase
    /// cylinder").
    public enum MoonCylinder: Sendable, Hashable {
        /// As the 2021 model's pictures draw it [F2021 Figs. 6f, 7]: the sphere on the drum's
        /// face at its edge, turned by a rod across the face from under the Earth's dome (the
        /// default, owner, 2026-12-11). The 2021 text describes neither; this one part follows
        /// the pictures.
        case rodOnFront
        /// As Wright found the piece in Fragment C [W2006 pp.326–328]: the sphere in a hole at
        /// the drum's edge, its arbor in a groove behind the disc between two cheeks.
        case arborBehind
    }

    public var moonCylinder: MoonCylinder

    /// What the crank's knob is made of (`Crank`, "The knob"). The knob is hypothetical and no
    /// paper describes it; its design is this project's (owner, 2026-12-12, step 48), turned on a
    /// lathe in either material, the same shape. Only its look changes.
    public enum KnobMaterial: Sendable, Hashable {
        /// Turned wood, like the case (the default, owner, 2026-12-12).
        case wood
        /// Turned bronze, like the gearing.
        case bronze
    }

    public var knob: KnobMaterial

    /// How the dials keep time with the sky.
    public enum Time: Sendable, Equatable {
        /// The gearing runs on from the epoch, set up once in 205 BC, drifting from the sky as the
        /// real machine would (the default, owner, 2026-12-06).
        case faithful
        /// Set up again on a chosen date, so the dials look right then (`Reanchor`).
        case reanchored(Reanchor)
    }

    public var time: Time

    /// The re-anchoring, if the dials are re-anchored.
    public var reanchor: Reanchor? {
        if case .reanchored(let r) = time { return r }
        return nil
    }

    public init(pointerReset: PointerReset = .automatic, leapStep: LeapStep = .automatic,
                moonPhase: MoonPhase = .differential, calendarRing: CalendarRingKind = .egyptian365,
                planetCalibration: PlanetCalibration = .wholeTooth, dragonHand: Bool = true,
                moonCylinder: MoonCylinder = .rodOnFront, knob: KnobMaterial = .wood, time: Time = .faithful) {
        self.time = time
        self.pointerReset = pointerReset
        self.calendarRing = calendarRing
        self.leapStep = leapStep
        self.moonPhase = moonPhase
        self.planetCalibration = planetCalibration
        self.dragonHand = dragonHand
        self.moonCylinder = moonCylinder
        self.knob = knob
    }

    /// Every option at its default: the pure 2021 model.
    public static let standard = ReconstructionOptions()
}
