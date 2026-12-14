#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// ΔT, the difference between the uniform time the sky's formulas run on (Terrestrial Time) and
/// Universal Time, which follows the Earth's slowing rotation: about 3.6 hours in 205 BC, about
/// a minute today. The mechanism's moments are in UT, the formulas in `SunAndMoon` and
/// `PlanetOrbits` take TT, so every moment is moved on by ΔT first.
///
/// Espenak & Meeus's polynomials for −1999 to +3000, as NASA's Five Millennium Canon uses them
/// [EM2006]; the dates the mechanism covers, 500 BC to AD 2100, fall in their −500 to +2150 pieces.
/// The lunar-ephemeris correction they list is for the Canon's ELP-2000/82 Moon only, so it is
/// left out.
public enum DeltaT {
    /// ΔT in seconds for a decimal year (2000.5 is the middle of 2000; astronomical years, so 205 BC
    /// is −204), by Espenak & Meeus's pieces [EM2006].
    public static func seconds(decimalYear y: Double) -> Double {
        func longTerm(_ y: Double) -> Double {
            let u = (y - 1820) / 100
            return -20 + 32 * u * u  // [EM2006]
        }
        switch y {
        case ..<(-500):
            return longTerm(y)
        case ..<500:
            let u = y / 100
            return polynomial(u, [10583.6, -1014.41, 33.78311, -5.952053, -0.1798452, 0.022174192, 0.0090316521])  // [EM2006]
        case ..<1600:
            let u = (y - 1000) / 100
            return polynomial(u, [1574.2, -556.01, 71.23472, 0.319781, -0.8503463, -0.005050998, 0.0083572073])  // [EM2006]
        case ..<1700:
            let t = y - 1600
            return 120 - 0.9808 * t - 0.01532 * t * t + t * t * t / 7129  // [EM2006]
        case ..<1800:
            let t = y - 1700
            return 8.83 + 0.1603 * t - 0.0059285 * t * t + 0.00013336 * t * t * t - pow(t, 4) / 1_174_000  // [EM2006]
        case ..<1860:
            let t = y - 1800
            return polynomial(t, [13.72, -0.332447, 0.0068612, 0.0041116, -0.00037436, 0.0000121272, -0.0000001699, 0.000000000875])  // [EM2006]
        case ..<1900:
            let t = y - 1860
            return 7.62 + 0.5737 * t - 0.251754 * t * t + 0.01680668 * pow(t, 3) - 0.0004473624 * pow(t, 4) + pow(t, 5) / 233_174  // [EM2006]
        case ..<1920:
            let t = y - 1900
            return polynomial(t, [-2.79, 1.494119, -0.0598939, 0.0061966, -0.000197])  // [EM2006]
        case ..<1941:
            let t = y - 1920
            return polynomial(t, [21.20, 0.84493, -0.076100, 0.0020936])  // [EM2006]
        case ..<1961:
            let t = y - 1950
            return 29.07 + 0.407 * t - t * t / 233 + t * t * t / 2547  // [EM2006]
        case ..<1986:
            let t = y - 1975
            return 45.45 + 1.067 * t - t * t / 260 - t * t * t / 718  // [EM2006]
        case ..<2005:
            let t = y - 2000
            return polynomial(t, [63.86, 0.3345, -0.060374, 0.0017275, 0.000651814, 0.00002373599])  // [EM2006]
        case ..<2050:
            let t = y - 2000
            return polynomial(t, [62.92, 0.32217, 0.005589])  // [EM2006]
        case ..<2150:
            return longTerm(y) - 0.5628 * (2150 - y)  // [EM2006]
        default:
            return longTerm(y)
        }
    }

    /// The decimal year of a Julian day: Julian years of 365.25 days from J2000.0, 2000 January 1
    /// at noon TT. Off from the calendar's by at most a few days, which moves ΔT by under a second.
    public static func decimalYear(julianDay: Double) -> Double {
        2000 + (julianDay - 2_451_545) / 365.25
    }

    /// Julian centuries of TT from J2000.0 at a moment given as a Julian day in UT: the time
    /// argument T of every formula in `SunAndMoon` and `PlanetOrbits`.
    public static func centuriesTT(julianDayUT: Double) -> Double {
        let tt = julianDayUT + seconds(decimalYear: decimalYear(julianDay: julianDayUT)) / 86_400
        return (tt - 2_451_545) / 36_525
    }

    /// c₀ + c₁x + c₂x² + …, by Horner's rule.
    static func polynomial(_ x: Double, _ c: [Double]) -> Double {
        c.reversed().reduce(0) { $0 * x + $1 }
    }
}
