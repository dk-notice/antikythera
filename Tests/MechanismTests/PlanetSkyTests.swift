import Foundation
import Testing
@testable import Mechanism

/// The planets against the real sky: JPL Horizons' DE441 heliocentric longitudes of the planets and
/// the Earth in two windows, 205–150 BC and AD 1950–2004, every 10 days, fetched once by
/// `scripts/fetch-planets.py` into `Data/jpl-planets.csv` [JPL].
///
/// The gearing fixes each planet's synodic angle (its longitude round the Sun less the Earth's,
/// `Planet.synodicAngle`), so that is what is compared. The residual (mechanism minus sky) is
/// fitted by least squares to the errors the mechanism is known to make: an offset, a steady
/// drift, and in each window the planet's and the Earth's equations of center, which circles
/// turning evenly leave out. Two windows about 2,150 years apart pin the drift down to a few
/// ten-thousandths of a degree a year. As in `SkyTests`, each test is two-sided: the
/// mechanism must be wrong in exactly its known ways, so a modern ephemeris slipped in fails.
@Suite struct PlanetSkyTests {
    struct Row { let julianDay: Double; let earth: Double; let planets: [Planet.Name: Double] }

    static let rows: [Row] = {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Data/jpl-planets.csv")
        guard let text = try? String(contentsOf: file, encoding: .utf8) else { return [] }
        return text.split(whereSeparator: \.isNewline).dropFirst().map { line in
            let f = line.split(separator: ",").map { Double($0)! }
            return Row(julianDay: f[0], earth: f[1], planets: Dictionary(uniqueKeysWithValues: zip(Planet.Name.allCases, f[2...])))
        }
    }()

    /// Mean longitude L₀ + L₁T and perihelion ϖ₀ + ϖ₁T, degrees, T in Julian centuries from
    /// J2000, and eccentricity e₀ + e₁T, of the Earth and the planets [M1998 ch.31, Table 31.A].
    struct Elements { let l0, l1, p0, p1, e0, e1: Double }
    static let earth = Elements(l0: 100.466449, l1: 36000.7698231, p0: 102.937348, p1: 1.7195269, e0: 0.01670862, e1: -0.000042037)  // [M1998 Table 31.A]
    static let elements: [Planet.Name: Elements] = [
        .mercury: Elements(l0: 252.250906, l1: 149474.0722491, p0: 77.456119, p1: 1.5564775, e0: 0.20563175, e1: 0.000020406),   // [M1998 Table 31.A]
        .venus: Elements(l0: 181.979801, l1: 58519.2130302, p0: 131.563707, p1: 1.4022188, e0: 0.00677188, e1: -0.000047766),    // [M1998 Table 31.A]
        .mars: Elements(l0: 355.433275, l1: 19141.6964746, p0: 336.060234, p1: 1.8410331, e0: 0.09340062, e1: 0.000090483),      // [M1998 Table 31.A]
        .jupiter: Elements(l0: 34.351484, l1: 3036.3027879, p0: 14.331309, p1: 1.6126668, e0: 0.04849485, e1: 0.000163244),      // [M1998 Table 31.A]
        .saturn: Elements(l0: 50.077471, l1: 1223.5110141, p0: 93.056787, p1: 1.9637694, e0: 0.05550862, e1: -0.000346818),      // [M1998 Table 31.A]
    ]

    static func meanAnomaly(_ e: Elements, julianDay: Double) -> Double {
        let t = (julianDay - 2451545) / 36525
        return (e.l0 + e.l1 * t - e.p0 - e.p1 * t) * SkyTests.degree
    }

    /// The ancient window's middle, 177 BC, in Julian centuries from J2000.
    static let ancientCenturies = (177.5 + 1999.0) / -100

    struct Fit { let drift, planetSwing, earthSwing, leftover: Double }

    /// The synodic angle's residual, fitted: offset, drift (degrees a Julian year), and in each
    /// window the first three harmonics of the planet's mean anomaly and the first two of the
    /// Earth's. The swings are the ancient window's first harmonics.
    static let fits: [Planet.Name: Fit] = Dictionary(uniqueKeysWithValues: Planet.Name.allCases.map { name in
        var x: [[Double]] = [], y: [Double] = []
        for row in rows {
            let moment = Moment(julianDay: Fraction(Int128((row.julianDay * 10).rounded()), 10))
            let years = (row.julianDay - Epoch.moment.julianDay.doubleValue) / 365.25
            let mp = meanAnomaly(elements[name]!, julianDay: row.julianDay), me = meanAnomaly(earth, julianDay: row.julianDay)
            let modern = row.julianDay > 2_000_000 ? 1.0 : 0.0
            var columns = [1, years]
            for window in [1 - modern, modern] {
                for h in 1...3 { columns += [window * sin(Double(h) * mp), window * cos(Double(h) * mp)] }
                for h in 1...2 { columns += [window * sin(Double(h) * me), window * cos(Double(h) * me)] }
            }
            x.append(columns)
            let sky = row.planets[name]! - row.earth
            y.append(SkyTests.difference(Planet(name, at: moment).synodicAngle, sky))
        }
        let c = SkyTests.fit(x, y)
        let leftover = zip(x, y).map { row, value in value - zip(row, c).map(*).reduce(0, +) }
        let rms = sqrt(leftover.map { $0 * $0 }.reduce(0, +) / Double(leftover.count))
        return (name, Fit(drift: c[1], planetSwing: hypot(c[2], c[3]), earthSwing: hypot(c[8], c[9]), leftover: rms))
    })

    @Test func dataIsThere() {
        #expect(Self.rows.count > 4_000, "Data/jpl-planets.csv missing or unreadable: run scripts/fetch-planets.py")
    }

    /// The synodic angle turns by the train's period relation each of b1's turns, 365¼ days,
    /// while the sky's turns at the difference of the planet's and the Earth's mean motions
    /// [M1998 Table 31.A]. Two errors add up: the period relation's own [F2021-SI Tables S5–S6]
    /// and the mechanism's year, 365¼ days rather than the sidereal year, which those tables
    /// take as exact. For Mars, Jupiter and Saturn the tables' values plus that year's share give
    /// the expected drift within 0.0001° a year; Venus's within about 0.001°, Mercury's not, since the
    /// tables round Mercury's orbital period to 0.240840 years (0.240842 in sidereal years, as
    /// the tables count), which shifts its
    /// error by about 0.013° a year. The tolerance, 0.0004° a year (about 0.9° across the two
    /// windows), is chosen for what Meeus's mean elements leave out, mostly Jupiter's and Saturn's
    /// pull on each other (the "great inequality", most of a degree for Saturn over centuries).
    @Test(arguments: Planet.Name.allCases) func planetDriftsByItsPeriodRelationAndTheMechanismsYear(_ name: Planet.Name) {
        let e = Self.elements[name]!
        let expected = Planet.Train.of(name).signedSynodicTurnsPerYear.doubleValue * 360 - (e.l1 - Self.earth.l1) / 100  // [M1998 Table 31.A]
        #expect(abs(Self.fits[name]!.drift - expected) < 0.0004, "\(name): drift \(Self.fits[name]!.drift)° a year, expected \(expected)°")
    }

    /// The gearing turns every planet and the Earth on circles at an even rate, so the residual
    /// keeps both real orbits' equations of center at full size: for a planet, 2e − e³/4 radians
    /// at first harmonic, with e at 177 BC [M1998 Table 31.A] (Mercury 23.39°, Mars 10.47°,
    /// Saturn 7.22°, Jupiter 5.15°, Venus 0.90°), and the Earth's 2.02°. The tolerance, 0.1°, is
    /// chosen: a third of the smallest swing's own size would fail a model with a real orbit.
    @Test(arguments: Planet.Name.allCases) func planetHasNoEquationOfCenter(_ name: Planet.Name) {
        let e = Self.elements[name]!.e0 + Self.elements[name]!.e1 * Self.ancientCenturies
        let earthE = Self.earth.e0 + Self.earth.e1 * Self.ancientCenturies
        let fit = Self.fits[name]!
        #expect(abs(fit.planetSwing - (2 * e - e * e * e / 4) / SkyTests.degree) < 0.1, "\(name): swing \(fit.planetSwing)°")
        #expect(abs(fit.earthSwing - 2 * earthE / SkyTests.degree) < 0.05, "\(name): the Earth's swing \(fit.earthSwing)°")
    }

    /// With the drift and both equations of center taken out, what is left is under 0.2° rms: the
    /// planets' pull on each other and the higher harmonics left out of the fit.
    @Test(arguments: Planet.Name.allCases) func planetIsWrongOnlyInThoseWays(_ name: Planet.Name) {
        #expect(Self.fits[name]!.leftover < 0.2, "\(name): \(Self.fits[name]!.leftover)° rms left")
    }
}
