import Foundation
import Testing
@testable import Mechanism

/// Where each planet's ring points, against where the planet was in the sky seen from the Earth:
/// JPL Horizons' DE441 apparent geocentric longitudes, ecliptic and equinox of date, every 10 days
/// in 205–150 BC and AD 1950–2004 (`Data/jpl-planets-geocentric.csv`, fetched by
/// `scripts/fetch-planets.py`) [JPL].
///
/// The gearing moves every planet and the Earth on circles at even speeds, so a ring is wrong by
/// what circles leave out of oval orbits: up to a few degrees, and for Mars near opposition, when
/// it is close and its orbit's ovalness is seen large, tens of degrees. That error is worked out
/// here for every row: the same picture drawn with circles (each planet's distance from Table S9's
/// pins, its synodic angle turning by its period relation, both typed below from the papers, not
/// read from `Planet.Train`), less the same planets on Kepler's ellipses from Meeus's mean
/// elements. Only one number comes from Mechanism: where it set the pin gear on the calibration
/// date, which other tests hold to the sky's synodic angle (`predictedError`). The ring's
/// actual error (mechanism minus JPL) must match that prediction closely. Two-sided, as
/// `PlanetSkyTests`: a ring pointing the right way would fail as surely as one pointing wrong.
@Suite struct PlanetRingSkyTests {
    struct Row { let julianDay: Double; let planets: [Planet.Name: Double] }

    static let rows: [Row] = {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Data/jpl-planets-geocentric.csv")
        guard let text = try? String(contentsOf: file, encoding: .utf8) else { return [] }
        return text.split(whereSeparator: \.isNewline).dropFirst().map { line in
            let f = line.split(separator: ",").map { Double($0)! }
            return Row(julianDay: f[0], planets: Dictionary(uniqueKeysWithValues: zip(Planet.Name.allCases, f[1...])))
        }
    }()

    static func moment(_ julianDay: Double) -> Moment {
        Moment(julianDay: Fraction(Int128((julianDay * 10).rounded()), 10))
    }

    // MARK: The sky on ellipses

    /// Mean longitude, perihelion and eccentricity as `PlanetSkyTests.Elements`, plus the semi-major
    /// axis in AU [M1998 Table 31.A].
    static let semiMajorAxes: [Planet.Name: Double] = [
        .mercury: 0.387098310, .venus: 0.723329820, .mars: 1.523679342, .jupiter: 5.202603191, .saturn: 9.554909596,  // [M1998 Table 31.A]
    ]

    /// A body's heliocentric place on its ellipse, ecliptic of date, AU.
    static func onEllipse(_ e: PlanetSkyTests.Elements, a: Double, julianDay: Double) -> SIMD2<Double> {
        let t = (julianDay - 2451545) / 36525
        let ecc = e.e0 + e.e1 * t
        let m = PlanetSkyTests.meanAnomaly(e, julianDay: julianDay)
        var u = m
        for _ in 0..<30 { u = m + ecc * sin(u) }
        let anomaly = 2 * atan2(sqrt(1 + ecc) * sin(u / 2), sqrt(1 - ecc) * cos(u / 2))
        let r = a * (1 - ecc * cos(u)), longitude = anomaly + (e.p0 + e.p1 * t) * SkyTests.degree
        return SIMD2(r * cos(longitude), r * sin(longitude))
    }

    /// The planet's geocentric longitude on Kepler's ellipses, degrees.
    static func kepler(_ name: Planet.Name, julianDay: Double) -> Double {
        let earth = onEllipse(PlanetSkyTests.earth, a: 1, julianDay: julianDay)
        let planet = onEllipse(PlanetSkyTests.elements[name]!, a: semiMajorAxes[name]!, julianDay: julianDay)
        let seen = planet - earth
        return atan2(seen.y, seen.x) / SkyTests.degree
    }

    // MARK: The sky on circles, as the gearing draws it

    /// Each planet's distance from the Sun in the Earth's, from the pins [F2021-SI Table S9], and
    /// its period relation, synodic cycles in years [F2021 Fig. 2]: forwards for Mercury and Venus,
    /// which overtake the Earth, backwards for the others.
    static let circles: [Planet.Name: (distance: Double, synodicTurnsPerYear: Double)] = [
        .mercury: (14.04 / 36.0, 1513.0 / 480),   // [F2021-SI Table S9; F2021 Fig. 2]
        .venus: (20.01 / 27.8, 289.0 / 462),      // [F2021-SI Table S9; F2021 Fig. 2]
        .mars: (10.00 / 6.58, -133.0 / 284),      // [F2021-SI Table S9; F2021 Fig. 2]
        .jupiter: (8.22 / 1.58, -315.0 / 344),    // [F2021-SI Table S9; F2021 Fig. 2]
        .saturn: (14.37 / 1.50, -427.0 / 442),    // [F2021-SI Table S9; F2021 Fig. 2]
    ]

    /// The direction from the Earth of a planet `distance` from the Sun, `synodicAngle` past the
    /// Earth's heliocentric longitude, with the Sun at `sun`, degrees.
    static func seen(sun: Double, synodicAngle: Double, distance: Double) -> Double {
        let s = sun * SkyTests.degree, p = (sun + 180 + synodicAngle) * SkyTests.degree
        return atan2(sin(s) + distance * sin(p), cos(s) + distance * cos(p)) / SkyTests.degree
    }

    /// The circles' error on `julianDay` (circles minus ellipses), set as the mechanism is set on
    /// `calibration`: the synodic angle `settingTheSynodicAngle`, where the mechanism put its pin gear
    /// then (`PlanetTests/wholeToothCalibrationIsWithinHalfAToothOfExact` and
    /// `ReanchorSkyTests/planetsAreRightOnTheAnchorDate` check that is the sky's, to the tooth), the marker so the
    /// ring reads the ellipses' longitude then. The Sun turns with b1, once in 365¼ days
    /// [F2021-SI p.53], from the mean Sun's place on the calibration date [M1998 Table 31.A]; the
    /// synodic angle by the period relation in those years.
    static func predictedError(_ name: Planet.Name, julianDay: Double, calibration: Double, settingTheSynodicAngle: Double) -> Double {
        let circle = circles[name]!
        let years = (julianDay - calibration) / 365.25
        let sunThen = PlanetSkyTests.earth.l0 + PlanetSkyTests.earth.l1 * (calibration - 2451545) / 36525 + 180
        let synodicAngle = settingTheSynodicAngle + circle.synodicTurnsPerYear * 360 * years
        let marker = kepler(name, julianDay: calibration)
            - seen(sun: sunThen, synodicAngle: settingTheSynodicAngle, distance: circle.distance)
        let ring = seen(sun: sunThen + 360 * years, synodicAngle: synodicAngle, distance: circle.distance) + marker
        return SkyTests.difference(ring, kepler(name, julianDay: julianDay))
    }

    /// One window's rows compared: the ring's error (mechanism minus JPL), and what is left of it
    /// once the circles' predicted error is taken away, degrees.
    /// With no rows (the data file missing), both are infinite, so every test fails rather than
    /// crashes, and `dataIsThere` says why.
    struct Comparison { let errorRMS, leftoverLargest: Double }

    static func compare(_ name: Planet.Name, modern: Bool, _ options: ReconstructionOptions, calibratedOn calibration: Moment) -> Comparison {
        let setting = Planet(name, at: calibration, options: options).synodicAngle
        var errors: [Double] = [], leftovers: [Double] = []
        for row in rows where (row.julianDay > 2_000_000) == modern {
            let error = SkyTests.difference(Planet(name, at: moment(row.julianDay), options: options).longitude, row.planets[name]!)
            let predicted = predictedError(name, julianDay: row.julianDay, calibration: calibration.julianDay.doubleValue,
                                           settingTheSynodicAngle: setting)
            errors.append(error)
            leftovers.append(SkyTests.difference(error, predicted))
        }
        guard !errors.isEmpty else { return Comparison(errorRMS: .infinity, leftoverLargest: .infinity) }
        return Comparison(errorRMS: sqrt(errors.map { $0 * $0 }.reduce(0, +) / Double(errors.count)),
                          leftoverLargest: leftovers.map(abs).max()!)
    }

    static let exact = ReconstructionOptions(planetCalibration: .exact)

    // MARK: Tests

    @Test func dataIsThere() {
        #expect(Self.rows.count == PlanetSkyTests.rows.count, "Data/jpl-planets-geocentric.csv missing or unreadable: run scripts/fetch-planets.py")
        #expect(zip(Self.rows, PlanetSkyTests.rows).allSatisfy { $0.julianDay == $1.julianDay })
    }

    /// What the prediction leaves out, so the ring's error may differ from it by up to 1° (chosen:
    /// the largest seen is 0.66°, Saturn's, run on to AD 1950–2004): the planets' pulls on each
    /// other, mostly Jupiter's and Saturn's "great inequality"; the orbits' tilts, drawn flat in both
    /// models; the light's travel time, aberration and nutation in JPL's apparent places.
    static let tolerance = 1.0

    /// In 205–150 BC, set at the epoch to the tooth or exactly, each ring is wrong by what circles
    /// leave out, and by nothing else: never right, as an ephemeris would be (Venus, the roundest
    /// orbit, is the least wrong, 1.9° rms set to the tooth and 1.6° exactly; Mars the most, up to
    /// 33° to the tooth and 36° exactly, near opposition).
    @Test(arguments: Planet.Name.allCases) func ringErrsExactlyAsCirclesDo(_ name: Planet.Name) {
        for options in [ReconstructionOptions.standard, Self.exact] {
            let c = Self.compare(name, modern: false, options, calibratedOn: Epoch.moment)
            #expect(c.leftoverLargest < Self.tolerance, "\(name), \(options.planetCalibration): \(c.leftoverLargest)° from the circles' error")
            #expect(c.errorRMS > 1, "\(name): \(c.errorRMS)° rms, too close to the sky for circles")  // chosen: Venus, the least, 1.6° (exact)
        }
    }

    /// Re-anchored on 1977 May 19, each ring in AD 1950–2004 is wrong in the same way as at the
    /// epoch: the anchoring sets the pin gear and the marker again and puts no ellipse in.
    @Test(arguments: Planet.Name.allCases) func reanchoredRingErrsAsAtTheEpoch(_ name: Planet.Name) {
        let exact = ReconstructionOptions(planetCalibration: .exact, time: .reanchored(ReanchorSkyTests.anchor))
        for options in [ReanchorSkyTests.reanchored, exact] {
            let c = Self.compare(name, modern: true, options, calibratedOn: ReanchorSkyTests.anchorDate)
            #expect(c.leftoverLargest < Self.tolerance, "\(name), \(options.planetCalibration): \(c.leftoverLargest)° from the circles' error")
            #expect(c.errorRMS > 1, "\(name): \(c.errorRMS)° rms, too close to the sky for circles")  // chosen: Venus, the least, 2.2° (exact)
        }
    }

    /// Run on faithfully from the epoch to AD 1950–2004, each ring still points where circles turning
    /// by the period relations, with a Sun turning once in 365¼ days, would: 15° or more off the sky
    /// (Mars the least, 19° rms), mostly from b1's year, which by then leaves the Sun 17° behind.
    @Test(arguments: Planet.Name.allCases) func faithfulRingRunsOnByItsGearingForTwoThousandYears(_ name: Planet.Name) {
        let c = Self.compare(name, modern: true, .standard, calibratedOn: Epoch.moment)
        #expect(c.leftoverLargest < Self.tolerance, "\(name): \(c.leftoverLargest)° from the circles' error")
        #expect(c.errorRMS > 15, "\(name): \(c.errorRMS)° rms")  // chosen: Mars, the least, 18.9°
    }
}
