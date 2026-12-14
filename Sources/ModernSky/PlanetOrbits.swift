#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The five planets' and the Earth's places by Keplerian orbits whose elements change slowly with
/// time: Standish's approximate positions, fitted to JPL's ephemeris for 3000 BC to AD 3000, good
/// to 20″ (Mercury) to 1000″ (Saturn) in heliocentric longitude over that span [S1992, Table 2a,
/// 2b]. Here they give the real sky a re-anchored mechanism is set to (Mechanism's `Reanchor`):
/// each planet's synodic angle and its geocentric longitude.
///
/// The elements are referred to the ecliptic and equinox of J2000; a longitude of date adds the
/// general precession since then [M1998 ch.21]. That leaves out the slow tilt of the ecliptic
/// itself, under 0.05° in longitude for the planets' latitudes over 2,200 years. Light time,
/// aberration and nutation are left out too: together under 0.01° for the planets.
public enum PlanetOrbits {
    public enum Body: String, CaseIterable, Sendable {
        case mercury, venus, earth, mars, jupiter, saturn
    }

    /// One body's elements: a (au), e, I, L, ϖ, Ω (degrees) and each one's rate a century; for
    /// Jupiter and Saturn the extra terms b, c, s, f for the mean anomaly [S1992].
    struct Elements {
        let a: (Double, Double), e: (Double, Double), i: (Double, Double)
        let l: (Double, Double), perihelion: (Double, Double), node: (Double, Double)
        var b = 0.0, c = 0.0, s = 0.0, f = 0.0
    }

    /// Table 2a, for 3000 BC to AD 3000; the Earth is the Earth–Moon barycenter, which lies at
    /// most 4,700 km from the Earth's center, 0.002° as seen from the Sun [S1992].
    static let elements: [Body: Elements] = [
        .mercury: Elements(a: (0.38709843, 0), e: (0.20563661, 0.00002123), i: (7.00559432, -0.00590158),                 // [S1992 Table 2a]
                           l: (252.25166724, 149472.67486623), perihelion: (77.45771895, 0.15940013), node: (48.33961819, -0.12214182)),
        .venus: Elements(a: (0.72332102, -0.00000026), e: (0.00676399, -0.00005107), i: (3.39777545, 0.00043494),          // [S1992 Table 2a]
                         l: (181.97970850, 58517.81560260), perihelion: (131.76755713, 0.05679648), node: (76.67261496, -0.27274174)),
        .earth: Elements(a: (1.00000018, -0.00000003), e: (0.01673163, -0.00003661), i: (-0.00054346, -0.01337178),        // [S1992 Table 2a]
                         l: (100.46691572, 35999.37306329), perihelion: (102.93005885, 0.31795260), node: (-5.11260389, -0.24123856)),
        .mars: Elements(a: (1.52371243, 0.00000097), e: (0.09336511, 0.00009149), i: (1.85181869, -0.00724757),            // [S1992 Table 2a]
                        l: (-4.56813164, 19140.29934243), perihelion: (-23.91744784, 0.45223625), node: (49.71320984, -0.26852431)),
        .jupiter: Elements(a: (5.20248019, -0.00002864), e: (0.04853590, 0.00018026), i: (1.29861416, -0.00322699),        // [S1992 Table 2a]
                           l: (34.33479152, 3034.90371757), perihelion: (14.27495244, 0.18199196), node: (100.29282654, 0.13024619),
                           b: -0.00012452, c: 0.06064060, s: -0.35635438, f: 38.35125000),                                 // [S1992 Table 2b]
        .saturn: Elements(a: (9.54149883, -0.00003065), e: (0.05550825, -0.00032044), i: (2.49424102, 0.00451969),         // [S1992 Table 2a]
                          l: (50.07571329, 1222.11494724), perihelion: (92.86136063, 0.54179478), node: (113.63998702, -0.25015002),
                          b: 0.00025899, c: -0.13434469, s: 0.87320147, f: 38.35125000),                                   // [S1992 Table 2b]
    ]

    /// A body's heliocentric place, au, in the ecliptic and equinox of J2000, at T Julian centuries
    /// of TT from J2000, by Standish's steps: the elements at T, the mean anomaly, Kepler's
    /// equation by Newton's method, the place in the orbit's plane, turned into the ecliptic [S1992].
    static func heliocentric(_ body: Body, centuries t: Double) -> (x: Double, y: Double, z: Double) {
        let el = elements[body]!
        let degree = Double.pi / 180
        let a = el.a.0 + el.a.1 * t, e = el.e.0 + el.e.1 * t
        let i = (el.i.0 + el.i.1 * t) * degree
        let l = el.l.0 + el.l.1 * t, perihelion = el.perihelion.0 + el.perihelion.1 * t
        let node = (el.node.0 + el.node.1 * t) * degree
        let argument = perihelion * degree - node
        var m = l - perihelion + el.b * t * t + el.c * cos(el.f * t * degree) + el.s * sin(el.f * t * degree)
        m = (m + 180).truncatingRemainder(dividingBy: 360)
        m = (m < 0 ? m + 360 : m) - 180
        let mRad = m * degree
        var bigE = mRad + e * sin(mRad)
        for _ in 0..<50 {
            let step = (mRad - (bigE - e * sin(bigE))) / (1 - e * cos(bigE))
            bigE += step
            if abs(step) < 1e-12 { break }
        }
        let xp = a * (cos(bigE) - e), yp = a * (1 - e * e).squareRoot() * sin(bigE)
        let (cw, sw, cn, sn, ci, si) = (cos(argument), sin(argument), cos(node), sin(node), cos(i), sin(i))
        return ((cw * cn - sw * sn * ci) * xp + (-sw * cn - cw * sn * ci) * yp,
                (cw * sn + sw * cn * ci) * xp + (-sw * sn + cw * cn * ci) * yp,
                (sw * si) * xp + (cw * si) * yp)
    }

    /// The general precession in longitude from J2000 to T, degrees: what turns a J2000 longitude
    /// into one of date [M1998 ch.21, eq. 21.5 with T = 0].
    static func precession(centuries t: Double) -> Double {
        (5029.0966 * t + 1.11113 * t * t - 0.000006 * t * t * t) / 3600  // [M1998 eq. 21.5]
    }

    /// A body's heliocentric ecliptic longitude, degrees, 0 ..< 360, in the ecliptic and equinox of
    /// J2000 (`ofDate` false) or of date.
    public static func heliocentricLongitude(_ body: Body, julianDayUT: Double, ofDate: Bool = true) -> Double {
        let t = DeltaT.centuriesTT(julianDayUT: julianDayUT)
        let p = heliocentric(body, centuries: t)
        return degrees(atan2(p.y, p.x) * 180 / .pi + (ofDate ? precession(centuries: t) : 0))
    }

    /// A planet's synodic angle: its heliocentric longitude less the Earth's, degrees, 0 ..< 360.
    /// The same in any equinox.
    public static func synodicAngle(_ body: Body, julianDayUT: Double) -> Double {
        let t = DeltaT.centuriesTT(julianDayUT: julianDayUT)
        let p = heliocentric(body, centuries: t), e = heliocentric(.earth, centuries: t)
        return degrees((atan2(p.y, p.x) - atan2(e.y, e.x)) * 180 / .pi)
    }

    /// A planet's geocentric ecliptic longitude, degrees, 0 ..< 360, in the ecliptic and equinox of
    /// date: the planet's place less the Earth's, seen from the Earth.
    public static func geocentricLongitude(_ body: Body, julianDayUT: Double) -> Double {
        let t = DeltaT.centuriesTT(julianDayUT: julianDayUT)
        let p = heliocentric(body, centuries: t), e = heliocentric(.earth, centuries: t)
        return degrees(atan2(p.y - e.y, p.x - e.x) * 180 / .pi + precession(centuries: t))
    }

    static func degrees(_ value: Double) -> Double {
        let d = value.truncatingRemainder(dividingBy: 360)
        let positive = d < 0 ? d + 360 : d
        // A hair below 0 can round up to 360 as a double.
        return positive < 360 ? positive : 0
    }
}
