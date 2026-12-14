#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The lunar pin-and-slot on the e3/e4 table: k1 carries a pin that runs in a radial slot on k2,
/// and k2's axis is set slightly off k1's. k1 turns evenly, so k2, following the pin, runs fast
/// while the pin is on the near side of k2's axis and slow on the far side: Hipparchos' lunar
/// anomaly, in the period of the anomalistic month [F2006; F2006-SN pp.21–22].
///
/// Only the ratio of offset to pin distance matters to the motion; the millimeters are kept for
/// drawing (step 4b).
public enum PinAndSlot {
    /// Distance between the axes of k1 and k2, mm: "about 1.1 mm", estimated from the CT
    /// [F2006 Fig. 6].
    public static let axisOffset = Fraction(11, 10)  // [F2006 Fig. 6]
    /// Distance of the pin from k1's axis, mm [F2006 Fig. 6].
    public static let pinDistance = Fraction(96, 10)  // [F2006 Fig. 6]

    /// Offset over pin distance: 11/96, about 0.115.
    public static let eccentricity = axisOffset / pinDistance

    /// The largest angle k2 gets ahead of or behind k1: arcsin(11/96), about 6.58° (F2006 rounds
    /// it to 6.5°), in radians.
    public static let largestCorrection = asin(eccentricity.doubleValue)

    /// How far the Moon is ahead of its mean place (negative: behind), in radians, when the
    /// anomaly has run `anomalyTurns` turns since apogee.
    ///
    /// At apogee the pin is on the far side of k2's axis, where k2 runs slowest, as the Moon does
    /// at apogee. With the pin at angle M past that point, k2's slot points along
    /// atan2(sin M, cos M + e) (the pin seen from k2's axis), so the correction is that minus M:
    /// zero at apogee and perigee, about −6.5° a quarter of the way round, +6.5° three quarters.
    /// The gearing after k2 (k2 ~ e6, e1 ~ b3, equal teeth) passes it to the Moon unchanged
    /// [F2006-SN p.22].
    public static func correction(anomalyTurns: Fraction) -> Double {
        correction(anomaly: anomalyTurns.fractionalPart.doubleValue * 2 * .pi, eccentricity: eccentricity.doubleValue)
    }

    /// The angle a slot pivoted off-center gets ahead of the pin driving it (negative: behind), in
    /// radians, when the pin is `anomaly` radians past the point farthest from the slot's pivot and
    /// the pivot's offset is `eccentricity` times the pin's distance from its own center. The
    /// same geometry as Hipparchos' eccentre: the true Sun's follower (`Sun`) uses it too.
    static func correction(anomaly m: Double, eccentricity e: Double) -> Double {
        let slot = atan2(sin(m), cos(m) + e)
        // Bring the difference into −π ..< π: both angles are taken from the same apogee line.
        var difference = slot - m
        if difference >= .pi { difference -= 2 * .pi }
        if difference < -.pi { difference += 2 * .pi }
        return difference
    }
}
