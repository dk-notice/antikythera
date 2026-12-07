/// Where the Moon pointer stands on the front zodiac at a moment, and the phase its sphere shows.
///
/// The Moon's mean motion comes from e2, the sidereal input (254 sidereal months in 19 years),
/// and the pin-and-slot on the e3/e4 table adds the lunar anomaly on top (`PinAndSlot`). The
/// phase is the 2021 two-gear differential: the Moon's rotation minus the mean Sun's, fed in from
/// b1 through b0 [F2021-SI §6.2.4]. Longitudes are ecliptic degrees on the mechanism's zodiac.
public struct Moon: Sendable, Equatable {
    /// The Moon's mean longitude, degrees, exactly; 0 ..< 360.
    public let meanLongitude: Fraction
    /// Turns of the lunar anomaly since apogee; 0 ..< 1 (`BackDials.lunarAnomalyTurns`).
    public let anomalyTurns: Fraction
    /// The pin-and-slot's correction to the mean longitude, degrees: between about −6.6° and +6.6°.
    public let anomalyCorrection: Double
    /// Where the Moon pointer stands: mean longitude plus the correction, degrees; 0 ..< 360.
    public let longitude: Double
    /// The phase sphere's turn: the Moon's longitude minus the mean Sun's, degrees; 0 ..< 360.
    /// 0 is new, 90 first quarter, 180 full, 270 last quarter.
    public let phase: Double

    public init(at moment: Moment) {
        let dials = BackDials(at: moment)
        // e2 turns anticlockwise from the front; e1 ~ b3 turns the Moon pointer the other way
        // round, eastward along the zodiac [F2006-SN p.22].
        meanLongitude = (Epoch.moonLongitude - BackGearing.e2.turns(at: moment) * Fraction(360))
            .modulo(Fraction(360))
        anomalyTurns = dials.lunarAnomalyTurns
        anomalyCorrection = PinAndSlot.correction(anomalyTurns: anomalyTurns) * 180 / .pi
        longitude = Self.degrees(meanLongitude.doubleValue + anomalyCorrection)
        phase = Self.degrees(longitude - dials.meanSunLongitude.doubleValue)
    }

    /// The phase's common name.
    public var phaseName: String { Self.phaseName(phase) }

    /// The common name of a phase angle in degrees: each of the eight is centered on its angle
    /// (new at 0°, first quarter at 90°…) and spans 45°.
    public static func phaseName(_ phase: Double) -> String {
        let names = ["new", "waxing crescent", "first quarter", "waxing gibbous",
                     "full", "waning gibbous", "last quarter", "waning crescent"]
        return names[Int(((degrees(phase) + 22.5) / 45).rounded(.down)) % 8]
    }

    /// An angle in degrees brought into 0 ..< 360.
    static func degrees(_ angle: Double) -> Double {
        let wrapped = angle.truncatingRemainder(dividingBy: 360)
        let positive = wrapped < 0 ? wrapped + 360 : wrapped
        // A hair below 0 can round up to 360 as a double.
        return positive < 360 ? positive : 0
    }
}
