#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The mean and true Sun at a moment. Hypothetical: no part of the true Sun's gearing survives.
///
/// The mean Sun is b1's turn: the Date pointer and the Circular Plate turn with it (`MainDrive`).
/// The true Sun is the 2021 model's three-gear mechanism on the Circular Plate [F2021-SI §4.3.1,
/// Fig. S23]: a fixed 56 at the center drives an idler 52 on the plate, which drives a second 56 on
/// the plate. Equal end gears with an idler between them make the second 56 keep its orientation
/// as the plate carries it round, so a pin on it always points the same way. A follower pivoted on
/// the central axis tracks the pin and carries the true Sun's pointer: the pin is the Sun on
/// Hipparchos' eccentre, its gear's center the eccentre's center, and the follower's pivot the
/// Earth [FJ2012 §3.3.3].
///
/// F2021 doesn't publish the pin's offset. It is Hipparchos' solar theory as Ptolemy gives it:
/// eccentricity 1/24, apogee at 65.5° [Almagest III.4], the apogee F2014 used to fix the epoch
/// [F2014-SI Note S5]; FJ2012's model has the same, a pin 2.1 mm off a gear 51.2 mm from the axis
/// [FJ2012 Fig. 42].
public struct Sun: Sendable, Equatable {
    /// The mean Sun's longitude, degrees, exactly; 0 ..< 360. The Date pointer reads it.
    public let meanLongitude: Fraction
    /// Turns of the solar anomaly since apogee: the mean Sun's distance past the apogee; 0 ..< 1.
    public let anomalyTurns: Fraction
    /// The follower's correction to the mean Sun, degrees: between about −2.39° and +2.39°.
    public let anomalyCorrection: Double
    /// Where the true Sun's pointer stands: mean longitude plus the correction, degrees; 0 ..< 360.
    public let longitude: Double

    /// Re-anchored, the Date pointer and the true Sun's pointer are both set on their tubes by
    /// whole calendar holes (`Reanchor.dateHoles`); the eccentre's pin still rides round with b1,
    /// so the anomaly is b1's mean Sun's, and the follower still points where the gearing puts it.
    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        meanLongitude = BackDials(at: moment, options: options).meanSunLongitude
        let geared = BackDials(at: moment).meanSunLongitude
        anomalyTurns = ((geared - Self.apogee) / Fraction(360)).modulo(Fraction(1))
        anomalyCorrection = PinAndSlot.correction(anomaly: anomalyTurns.doubleValue * 2 * .pi,
                                                  eccentricity: Self.eccentricity.doubleValue) * 180 / .pi
        longitude = Moon.degrees(meanLongitude.doubleValue + anomalyCorrection)
    }

    /// The gears of the true Sun's train, from the fixed gear out [F2021-SI Fig. S23].
    public static let fixedGear = 56, idler = 52, pinGear = 56  // [F2021-SI Fig. S23]

    /// The pin gear's turns a year, seen from outside the mechanism. The plate turns once a year
    /// with b1; on the plate the fixed gear turns −1, the idler +56/52, the pin gear −56/52 · 52/56
    /// = −1, so outside it turns 1 − 1 = 0: the pin keeps one direction and the anomaly's period is
    /// the year, the period relation (1, 1) [F2021-SI Fig. S23].
    public static let pinGearTurnsPerYear =
        Fraction(1) - Fraction(Int128(fixedGear), Int128(idler)) * Fraction(Int128(idler), Int128(pinGear))

    /// Hipparchos' eccentricity: 2½ parts in 60, the pin's offset over its gear's distance from the
    /// axis [Almagest III.4]. FJ2012's 2.1 / 51.2 mm is 0.041 [FJ2012 Fig. 42].
    public static let eccentricity = Fraction(1, 24)  // [Almagest III.4]
    /// The solar apogee's longitude, degrees: Gemini 5½° [Almagest III.4; F2014-SI Note S5].
    public static let apogee = Fraction(131, 2)  // [Almagest III.4; F2014-SI Note S5]

    /// The largest correction, either way: arcsin(1/24), about 2.39°, in radians.
    public static let largestCorrection = asin(eccentricity.doubleValue)
}
