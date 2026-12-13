import Foundation
import Testing
@testable import ModernSky

/// The modern sky's formulas against their published examples and against JPL Horizons' DE441,
/// the data `MechanismTests` already holds (`Tests/MechanismTests/Data/`, fetched by
/// `scripts/fetch-sky.py` and `scripts/fetch-planets.py`) [JPL].
@Suite struct ModernSkyTests {
    static let data = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("MechanismTests/Data")

    /// The file's rows after its header, each required to have `columns` values, so a missing or
    /// short file fails the test instead of trapping on an index.
    static func rows(_ file: String, columns: Int) throws -> [[Double]] {
        let text = try String(contentsOf: data.appendingPathComponent(file), encoding: .utf8)
        let rows = text.split(whereSeparator: \.isNewline).dropFirst().map { $0.split(separator: ",").map { Double($0) ?? .nan } }
        try #require(!rows.isEmpty && rows.allSatisfy { $0.count == columns }, "\(file)")
        return rows
    }

    /// a − b in degrees, in −180 ..< 180.
    static func difference(_ a: Double, _ b: Double) -> Double {
        let d = (a - b).truncatingRemainder(dividingBy: 360)
        return d >= 180 ? d - 360 : d < -180 ? d + 360 : d
    }

    // MARK: ΔT

    /// NASA's table of ΔT, −500 to 1950, with its standard errors, and the observed values to
    /// 2005 [EM2006, Tables 1 and 2]. The polynomials were fitted to these, so each must fall
    /// within its standard error, and within a second where it is observed.
    @Test func deltaTMatchesNASAsTable() {
        let historical: [(year: Double, seconds: Double, error: Double)] = [
            (-500, 17190, 430), (-400, 15530, 390), (-300, 14080, 360), (-200, 12790, 330), (-100, 11640, 290),
            (0, 10580, 260), (100, 9600, 240), (200, 8640, 210), (300, 7680, 180), (400, 6700, 160),
            (500, 5710, 140), (600, 4740, 120), (700, 3810, 100), (800, 2960, 80), (900, 2200, 70),
            (1000, 1570, 55), (1100, 1090, 40), (1200, 740, 30), (1300, 490, 20), (1400, 320, 20),
            (1500, 200, 20), (1600, 120, 20), (1700, 9, 5), (1750, 13, 2), (1800, 14, 1), (1850, 7, 1),
            (1900, -3, 1), (1950, 29, 1),
        ]  // [EM2006 Table 1]
        for row in historical {
            #expect(abs(DeltaT.seconds(decimalYear: row.year) - row.seconds) <= row.error, "ΔT in \(row.year)")
        }
        let observed: [(Double, Double)] = [(1955, 31.1), (1960, 33.2), (1965, 35.7), (1970, 40.2), (1975, 45.5),
                                            (1980, 50.5), (1985, 54.3), (1990, 56.9), (1995, 60.8), (2000, 63.8), (2005, 64.7)]  // [EM2006 Table 2]
        for (year, seconds) in observed {
            #expect(abs(DeltaT.seconds(decimalYear: year) - seconds) < 1, "ΔT in \(year)")
        }
    }

    /// The pieces join: at each year where one polynomial hands over to the next, the two agree to
    /// within a few seconds (a typo in a coefficient would show as a jump of minutes or hours).
    @Test func deltaTPiecesJoin() {
        for year in [-500.0, 500, 1600, 1700, 1800, 1860, 1900, 1920, 1941, 1961, 1986, 2005, 2050, 2150] {
            let jump = DeltaT.seconds(decimalYear: year) - DeltaT.seconds(decimalYear: year - 1e-9)
            #expect(abs(jump) < 2, "ΔT jumps \(jump) s at \(year)")
        }
    }

    // MARK: The mean Sun and Moon

    /// Meeus's worked examples, at the T they give: the Sun's mean longitude, 1992 October 13 at
    /// 0h TD (example 25.a); the Moon's mean longitude and anomaly, 1992 April 12 at 0h TD
    /// (example 47.a); the Moon's node, 1987 April 10 at 0h TD (example 22.a) [M1998].
    @Test func meanSunAndMoonMatchMeeussExamples() {
        func at(_ t: Double) -> SunAndMoon {
            SunAndMoon(julianDayUT: 2_451_545 + t * 36_525 - DeltaT.seconds(decimalYear: 2000 + t * 100) / 86_400)
        }
        func wrapped(_ d: Double) -> Double { PlanetOrbits.degrees(d) }
        #expect(abs(wrapped(at(-0.072183436).meanSunLongitude) - 201.80720) < 0.0001)  // [M1998 ex. 25.a]
        let moon = at(-0.077221081451)
        #expect(abs(wrapped(moon.meanMoonLongitude) - 134.290182) < 0.0001)  // [M1998 ex. 47.a]
        #expect(abs(wrapped(moon.moonAnomaly) - 5.150833) < 0.0001)          // [M1998 ex. 47.a]
        #expect(abs(wrapped(at(-0.127296372348).ascendingNode) - 11.2531) < 0.0001)  // [M1998 ex. 22.a]
    }

    /// Over 205–150 BC the true Sun swings about its mean by the equation of center, which
    /// averages out over whole years: JPL's Sun less the mean Sun averages to the aberration,
    /// −0.006°. Leaving out ΔT (3.6 hours then) would put it 0.15° off.
    @Test func meanSunIsTheSkysAverageIn200BC() throws {
        let rows = try Self.rows("jpl-sun-moon.csv", columns: 3)
        try #require(rows.count > 10_000)
        let mean = rows.map { Self.difference($0[1], SunAndMoon(julianDayUT: $0[0]).meanSunLongitude) }.reduce(0, +) / Double(rows.count)
        #expect(abs(mean - -0.0057) < 0.02)
    }

    /// The real Moon less the mean Moon over 205–150 BC, fitted to an offset and the first harmonic
    /// of the mean anomaly: the offset near zero, and the equation of center 6.289° sin M′ at the
    /// right phase [M1998 ch.47]. A wrong ΔT moves the offset by 0.55° an hour; a wrong anomaly
    /// turns the harmonic into the cosine.
    @Test func meanMoonAndItsAnomalyMatchTheSkyIn200BC() throws {
        var x: [[Double]] = [], y: [Double] = []
        for row in try Self.rows("jpl-sun-moon.csv", columns: 3) {
            let mean = SunAndMoon(julianDayUT: row[0])
            let m = mean.moonAnomaly * .pi / 180
            x.append([1, sin(m), cos(m)])
            y.append(Self.difference(row[2], mean.meanMoonLongitude))
        }
        let c = Self.fit(x, y)
        #expect(abs(c[0]) < 0.05)
        #expect(abs(c[1] - 6.289) < 0.05)  // [M1998 ch.47]
        #expect(abs(c[2]) < 0.05)
    }

    // MARK: The planets

    /// Standish's heliocentric longitudes (J2000) against JPL's in both windows, 205–150 BC and
    /// AD 1950–2004. Measured: up to 0.02° for the Earth, Mercury and Venus, 0.045° for Mars, 0.18°
    /// for Jupiter and 0.34° for Saturn, a little above the largest errors Standish gives for
    /// 3000 BC to AD 3000 [S1992]; JPL's places carry the light time from the Sun (about 0.006°
    /// for the Earth, always the same way), which Standish's don't. Bound: one and a half times
    /// Standish's figure, at least a minute of arc, plus 0.01° (chosen). A wrong coefficient
    /// moves a planet by degrees.
    @Test func planetsHeliocentricMatchJPLInBothWindows() throws {
        let rows = try Self.rows("jpl-planets.csv", columns: 7)
        try #require(rows.count > 3_000)
        let bodies: [(PlanetOrbits.Body, column: Int, arcseconds: Double)] = [
            (.earth, 1, 40), (.mercury, 2, 20), (.venus, 3, 40), (.mars, 4, 100), (.jupiter, 5, 600), (.saturn, 6, 1000),
        ]  // [S1992, accuracy for 3000 BC – AD 3000]
        for (body, column, arcseconds) in bodies {
            let worst = rows.map { abs(Self.difference(PlanetOrbits.heliocentricLongitude(body, julianDayUT: $0[0], ofDate: false), $0[column])) }.max()!
            #expect(worst < max(1.5 * arcseconds, 60) / 3600 + 0.01, "\(body) off by up to \(worst)°")
        }
    }

    /// At the epoch, FM1 (−204 May 12, 13:21 UT), each planet's synodic angle and its geocentric
    /// longitude of date against JPL's, the values the mechanism's planets are calibrated to
    /// (`Data/jpl-planets-epoch.csv`). Seen from the Earth the heliocentric errors grow by up to
    /// the ratio of the distances, and the ecliptic's own tilt since J2000 adds up to 0.05°: within
    /// 0.4° (chosen bound).
    @Test func planetsAtTheEpochMatchJPL() throws {
        let epoch = 1_646_679.0 + 81.0 / 1440  // −204 May 12, 13:21 UT: 1 h 21 min after the day's noon
        let rows = try Self.rows("jpl-planets-epoch.csv", columns: 3)
        let bodies: [PlanetOrbits.Body] = [.mercury, .venus, .mars, .jupiter, .saturn]
        try #require(rows.count == bodies.count)
        for (body, row) in zip(bodies, rows) {
            #expect(abs(Self.difference(PlanetOrbits.synodicAngle(body, julianDayUT: epoch), row[1])) < 0.4, "\(body) synodic angle")
            #expect(abs(Self.difference(PlanetOrbits.geocentricLongitude(body, julianDayUT: epoch), row[2])) < 0.4, "\(body) longitude")
        }
    }

    // MARK: Helpers

    /// Least squares by the normal equations, solved with Gauss–Jordan elimination.
    static func fit(_ x: [[Double]], _ y: [Double]) -> [Double] {
        let n = x[0].count
        var a = [[Double]](repeating: [Double](repeating: 0, count: n + 1), count: n)
        for (row, value) in zip(x, y) {
            for i in 0..<n {
                for j in 0..<n { a[i][j] += row[i] * row[j] }
                a[i][n] += row[i] * value
            }
        }
        for i in 0..<n {
            let p = (i..<n).max { abs(a[$0][i]) < abs(a[$1][i]) }!
            a.swapAt(i, p)
            for k in 0..<n where k != i {
                let factor = a[k][i] / a[i][i]
                for j in i...n { a[k][j] -= factor * a[i][j] }
            }
        }
        return (0..<n).map { a[$0][n] / a[$0][$0] }
    }
}

