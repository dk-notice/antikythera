/// The moment the mechanism's dials start from, and where each back pointer stands on its dial
/// then: the outcome of the epoch check (docs/features/back-gearing.md, "The epoch check").
///
/// The moment is FM1, the first full moon of the Saros dial: 205 BC (year −204) May 12, 13:21 UT
/// [F2014; F2014-SI Table S6]. Each starting reading is a published condition, or follows from
/// one through the gearing; each says which.
public enum Epoch {
    public static let date = CalendarDate(year: -204, month: 5, day: 12, hour: 13, minute: 21)!  // [F2014-SI Table S6]
    public static let moment = date.moment

    /// Synodic months per mechanism year: 235 months in 19 years of 365¼ days, the Metonic
    /// relation both spirals are geared to [F2008-SI].
    public static let monthsPerYear = Fraction(235, 19)

    /// The Saros pointer at FM1: 17/38 of the way through cell 1. In the Eclipse Year Model each
    /// month is 38 units from first crescent to first crescent and the nth full moon falls
    /// 38(n−1) + 17 units from the dial's start [F2014].
    public static let sarosCell = Fraction(17, 38)

    /// The Exeligmos pointer reads zero for the Saros cycle that starts with FM1's month
    /// [CE2014, abstract]: at zero when cell 1 begins, so at FM1 it has moved on by 17/38 of a month
    /// out of the 3 × 223 months of its turn.
    public static let exeligmosTurns = sarosCell / Fraction(3 * 223)

    /// Months from the start of Saros cell 1 to the start of Metonic year 1. The calendar epoch
    /// is the month beginning at the conjunction of 23 August 205 BC, the fourth month after
    /// FM1's [I2017 via J2020 §5]. Both spirals' months start at first crescent [F2008-SI; F2014],
    /// so Metonic cell 1 begins exactly where Saros cell 5 does. Where that falls against the
    /// sky is measured in the epoch check.
    public static let monthsFromSarosToMetonicStart = Fraction(4)

    /// Months from FM1 to the start of Metonic year 1: 135/38.
    public static let monthsToMetonicStart = monthsFromSarosToMetonicStart - sarosCell

    /// The start of Metonic year 1, the calendar epoch: 135/38 of the mechanism's months after FM1,
    /// 25 August 205 BC at about 11h UT (the month after the conjunction of 23 August).
    public static let metonicStart = moment.adding(days: monthsToMetonicStart * MainDrive.daysPerTurn / monthsPerYear)

    /// The Metonic pointer at FM1, in cells from the start of cell 1: 135/38 months before
    /// year 1 begins, so near the end of the previous 19-year cycle (in cell 232 of 235).
    public static let metonicCell = (-monthsToMetonicStart).modulo(Fraction(235))

    /// The Olympiad and Callippic pointers, in turns from straight down: both point straight
    /// down when Metonic year 1 begins [F2008-SI p.21; J2020 §5] (a hypothesis in both).
    public static let olympiadTurns = (-monthsToMetonicStart / monthsPerYear * Fraction(1, 4)).modulo(Fraction(1))
    public static let callippicTurns = (-monthsToMetonicStart / monthsPerYear * Fraction(1, 76)).modulo(Fraction(1))

    /// The mean Sun's ecliptic longitude at FM1 in the model, degrees: 46.53° (the sky's was
    /// 46.75°) [F2014; F2014-SI Table S5]. It sets b1's reading against the zodiac.
    public static let meanSunLongitude = Fraction(4653, 100)

    /// The Moon at apogee at FM1: lunar anomaly zero [F2014; CE2014].
    public static let lunarAnomalyTurns = Fraction(0)

    /// The Moon pointer at FM1, degrees: opposite the mean Sun, 226.53°. Not published: it
    /// follows from FM1 being the Saros dial's full moon with the Moon at apogee, where the
    /// pin-and-slot adds nothing, and from the phase sphere taking the mean Sun [F2021-SI §6.2.4]
    /// (step 2b).
    public static let moonLongitude = meanSunLongitude + Fraction(180)  // follows from FM1: not published (step 2b)
}
