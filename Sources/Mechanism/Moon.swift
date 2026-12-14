#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Where the Moon pointer stands on the front zodiac at a moment, and the phase its sphere shows.
///
/// The Moon's mean motion comes from e2, the sidereal input (254 sidereal months in 19 years),
/// and the pin-and-slot on the e3/e4 table adds the lunar anomaly on top (`PinAndSlot`). The
/// phase is the 2021 two-gear differential: the Moon's rotation minus the mean Sun's, fed in from
/// b1 through b0 [F2021-SI §6.2.4], or, as a setting, Carman & Di Cocco's pin-and-slot after it
/// [CDC2016]. Longitudes are ecliptic degrees on the mechanism's zodiac.
public struct Moon: Sendable, Equatable {
    /// The Moon's mean longitude, degrees, exactly; 0 ..< 360.
    public let meanLongitude: Fraction
    /// Turns of the lunar anomaly since apogee; 0 ..< 1 (`BackDials.lunarAnomalyTurns`).
    public let anomalyTurns: Fraction
    /// The pin-and-slot's correction to the mean longitude, degrees: between about −6.6° and +6.6°.
    public let anomalyCorrection: Double
    /// Where the Moon pointer stands: mean longitude plus the correction, degrees; 0 ..< 360.
    public let longitude: Double
    /// The Moon's longitude minus the mean Sun's, degrees; 0 ..< 360: what the differential
    /// passes on towards the phase sphere [F2021-SI §6.2.4].
    public let elongation: Double
    /// The phase the sphere shows, degrees; 0 ..< 360. 0 is new, 90 the half moon waxing, 180
    /// full, 270 the half moon waning. With the 2021 differential it is the elongation; with
    /// Carman & Di Cocco's pin-and-slot it runs ahead of it while waxing and behind while waning.
    public let phase: Double

    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        let dials = BackDials(at: moment, options: options)
        // e2 turns anticlockwise from the front; e1 ~ b3 turns the Moon pointer the other way
        // round, eastward along the zodiac [F2006-SN p.22]. Re-anchored, the pointer is set on its
        // arbor to the Moon's mean motion since the epoch (`Reanchor.moonShift`).
        let mean = moment.adding(days: options.reanchor?.moonShift ?? Fraction(0))
        meanLongitude = (Epoch.moonLongitude - BackGearing.e2.turns(at: mean) * Fraction(360))
            .modulo(Fraction(360))
        anomalyTurns = dials.lunarAnomalyTurns
        anomalyCorrection = PinAndSlot.correction(anomalyTurns: anomalyTurns) * 180 / .pi
        longitude = Self.degrees(meanLongitude.doubleValue + anomalyCorrection)
        elongation = Self.degrees(longitude - dials.meanSunLongitude.doubleValue)
        switch options.moonPhase {
        case .differential:
            phase = elongation
        case .carmanDiCocco(let ratio):
            phase = Self.degrees(elongation + Self.phaseShift(elongation: elongation, sunDistanceInMoonDistances: ratio))
        }
    }

    /// How far Carman & Di Cocco's pin-and-slot turns the sphere ahead of the elongation, degrees.
    ///
    /// The pin goes round its axis with the elongation, a slot on a second axis follows it, and
    /// the slot turns the sphere [CDC2016 §3]. Seen with Earth and Moon held still, the pin's axis
    /// is the Earth, the pin the Sun, the slot's axis the Moon: the pin's distance stands for the
    /// Earth–Sun distance and the axes' offset for the Earth–Moon distance. The phase is the
    /// angle at the Moon between the Sun and the Earth taken from 180°, which is the elongation
    /// plus the angle at the Sun between the Earth and the Moon: atan2(r sin η, 1 − r cos η) with r
    /// the Moon's distance over the Sun's. Zero at new and full moon; at η = arccos(r) the sphere
    /// shows the half moon, 3.0° before quadrature with r = 1/19, as Aristarchus has it.
    static func phaseShift(elongation: Double, sunDistanceInMoonDistances ratio: Fraction) -> Double {
        let eta = elongation * .pi / 180, r = 1 / ratio.doubleValue
        return atan2(r * sin(eta), 1 - r * cos(eta)) * 180 / .pi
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
