/// Re-anchoring: the mechanism set up again on a chosen date, the way it was set up at the epoch,
/// so its dials look right then (step 8d; docs/features/re-anchor.md).
///
/// Run faithfully, the gearing runs on from 205 BC and drifts from the sky by its period
/// relations' errors: by AD 2026 the Date pointer is 17 days (about 17°) behind the mean Sun, the
/// back dials a week behind the Moon, the Moon pointer about 100° behind the Moon, and the planets
/// 4° (Mars) to 70° (Mercury) off. Re-anchored, every output is set again on the anchor date
/// by the same rule as at the epoch (owner, 2026-12-07): the Sun, the Moon and the back dials to
/// the sky's mean motions since the epoch (the epoch's own small offsets kept: the mean Sun 0.22°
/// short [F2014-SI Note S5], the Moon at apogee), the planets to their real places that day
/// (`Planet.Calibration`). From then on the gearing runs as before, so the drift builds up again
/// either side of the anchor.
///
/// The back dials', the Moon's and the nodes' corrections are shifts in time: the output reads, at
/// a moment, what the faithful gearing would read a fixed number of days later. That keeps every
/// reading an exact function of the moment, as the gears are. The Date pointer and the ring move by
/// whole holes, the planets by `Planet.Calibration`. The real sky's motion comes in as plain numbers (`Sky`):
/// Mechanism holds no modern formula, so the sky tests can still catch one slipped in (CLAUDE.md,
/// "Architecture"). The App gets the numbers from ModernSky.
///
/// What a person re-setting the bronze machine could do bounds the corrections: the Date pointer
/// and the calendar ring move together by whole holes, so the Egyptian date stays as it was, and
/// the Moon's anomaly moves by whole teeth of k1, which carries its pin (chosen, step 8d). So k1
/// and the Moon's train after it (`LunarTable`) and the planets' pin gears are re-meshed; every
/// other gear stays where the faithful gearing puts it, and the pointers, rings and the Dragon
/// Hand are set on their tubes and arbors: the Moon pointer then stands off b3 by a fixed angle,
/// and the true Sun's pointer off its follower, as each planet's ring stands off its follower.
/// The phase device's q1 always meshes b0 in the drawing, and the sphere, showing the re-anchored
/// phase, is set on q1's axle at a fixed angle.
public struct Reanchor: Sendable, Equatable {
    /// The real sky's motion from the epoch to the anchor date, and the planets' places there,
    /// degrees. The motions are unwrapped: whole turns included.
    public struct Sky: Sendable, Equatable {
        /// The mean Sun's motion along the zodiac since the epoch.
        public var meanSun: Double
        /// The mean Moon's motion since the epoch.
        public var meanMoon: Double
        /// The Moon's mean anomaly's motion since the epoch.
        public var moonAnomaly: Double
        /// The Moon's ascending node's motion since the epoch (negative: the nodes go backwards).
        public var ascendingNode: Double
        /// Each planet's synodic angle and geocentric longitude on the anchor date, as
        /// `Planet.Calibration` takes them at the epoch.
        public var planets: [Planet.Name: Planet.Calibration.Place]

        public init(meanSun: Double, meanMoon: Double, moonAnomaly: Double, ascendingNode: Double,
                    planets: [Planet.Name: Planet.Calibration.Place]) {
            self.meanSun = meanSun
            self.meanMoon = meanMoon
            self.moonAnomaly = moonAnomaly
            self.ascendingNode = ascendingNode
            self.planets = planets
        }
    }

    /// The anchor date: the moment the dials are set to the sky.
    public let moment: Moment
    public let sky: Sky

    /// Calendar holes the Date pointer and the calendar ring are both turned on by, forwards; the
    /// mean Sun's correction to the nearest whole day.
    public let dateHoles: Int
    /// Days the back dials' readings are taken ahead of the faithful gearing's: the lunar months'
    /// correction. The Metonic, Saros, Exeligmos, Games and Callippic pointers all ride one train
    /// from b1, so one shift sets them all.
    public let monthShift: Fraction
    /// Days the Moon's mean motion is taken ahead.
    public let moonShift: Fraction
    /// Days the Moon's anomaly is taken ahead: a whole number of k1's teeth.
    public let anomalyShift: Fraction
    /// Days the Dragon Hand is taken ahead.
    public let nodeShift: Fraction

    /// The years an anchor may fall in: where ModernSky's formulas hold. Standish's planets are
    /// fitted for 3000 BC to AD 3000 (`PlanetOrbits`); far outside it Mars's eccentricity passes 1
    /// and its place comes back as NaN (fresh-eyes review, step 14). Here, not in each app's
    /// `Anchoring`, so the Mac and the web refuse the same dates (fresh-eyes review, step 79).
    public static let years = -2999...3000

    /// Why a date outside `years` can't be an anchor, in both apps' words.
    public static let yearsRefusal = "anchor needs a date from 3000 BC to AD 3000, where the modern sky's formulas hold"

    public init(at moment: Moment, sky: Sky) {
        self.moment = moment
        self.sky = sky
        let years = MainDrive.turns(at: moment)  // b1's turns since the epoch
        let year = MainDrive.daysPerTurn

        // The mean Sun: b1 turns once a year.
        let sunCorrection = sky.meanSun - years.doubleValue * 360
        dateHoles = Int((sunCorrection * 365 / 360).rounded())

        // The months: the back dials count the Moon's turns past the mean Sun's, 235 in 19 years.
        let monthsPerYear = Epoch.monthsPerYear.doubleValue
        let monthCorrection = (sky.meanMoon - sky.meanSun) / 360 - years.doubleValue * monthsPerYear
        monthShift = Self.days(monthCorrection / monthsPerYear * year.doubleValue)

        // The mean Moon: e2's turns, the other way round (`Moon`).
        let moonPerYear = -BackGearing.e2.rate.doubleValue
        let moonCorrection = sky.meanMoon / 360 - years.doubleValue * moonPerYear
        moonShift = Self.days(moonCorrection / moonPerYear * year.doubleValue)

        // The anomaly: k1 turns on the table with e3 − e2 (`BackDials`), and can only be put back
        // where its teeth mesh e5's.
        // Exactly, so k1's teeth land exactly in e5's gaps.
        let anomalyPerYear = BackGearing.e3.rate - BackGearing.e2.rate
        let teeth = GearSpec.back("k1")!.teeth
        let anomalyTurns = sky.moonAnomaly / 360 - years.doubleValue * anomalyPerYear.doubleValue
        let wholeTeeth = Fraction(Int128((anomalyTurns * Double(teeth)).rounded()), Int128(teeth))
        anomalyShift = wholeTeeth / anomalyPerYear * year

        // The nodes: the Dragon Hand's train, −5/93 of a turn a year.
        let nodePerYear = DragonHand.turnsPerYear.doubleValue
        let nodeCorrection = sky.ascendingNode / 360 - years.doubleValue * nodePerYear
        nodeShift = Self.days(nodeCorrection / nodePerYear * year.doubleValue)
    }

    /// A number of days as an exact fraction, to the nearest second: a second moves the Moon by
    /// 0.00015°, far below what a dial shows.
    static func days(_ value: Double) -> Fraction {
        Fraction(Int128((value * 86_400).rounded()), 86_400)
    }
}
