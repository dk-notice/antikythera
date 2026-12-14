import Foundation
import Testing
@testable import Mechanism

/// Re-anchored against the real sky two thousand years after the epoch: JPL Horizons' DE441 Sun
/// and Moon for AD 1950–2004 (`Data/jpl-sun-moon-modern.csv`, fetched by `scripts/fetch-sky.py`)
/// and planets for the same years (`Data/jpl-planets.csv`) [JPL], with the dials re-anchored on
/// 1977 May 19, a date in the middle of the data.
///
/// Two-sided, as `SkyTests`: re-anchored, the mechanism must be as wrong as it was at the epoch
/// in 205 BC, no more and no less, so the anchoring neither leaves the drift in nor slips a modern
/// ephemeris in; run faithfully over the same years, it must show the drift.
@Suite struct ReanchorSkyTests {
    static let rows: [SkyTests.Row] = {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Data/jpl-sun-moon-modern.csv")
        guard let text = try? String(contentsOf: file, encoding: .utf8) else { return [] }
        return text.split(whereSeparator: \.isNewline).dropFirst().map { line in
            let f = line.split(separator: ",")
            let jd = Fraction(Int128((Double(f[0])! * 10).rounded()), 10)
            return SkyTests.Row(moment: Moment(julianDay: jd), sun: Double(f[1])!, moon: Double(f[2])!)
        }
    }()

    /// 1977 May 19, 12:00 UT: a row of both data files.
    static let anchorDate = Moment(julianDay: Fraction(2_443_283))
    static let anchor = ReanchorTests.reanchor(at: anchorDate)
    static let reanchored = ReconstructionOptions(time: .reanchored(anchor))
    /// The middle of the data, AD 1977, in Julian centuries from J2000.
    static let centuries = (1977.0 - 2000) / 100

    @Test func dataIsThere() {
        #expect(Self.rows.count > 10_000, "Data/jpl-sun-moon-modern.csv missing or unreadable: run scripts/fetch-sky.py")
        #expect(CalendarDate(Self.anchorDate) == CalendarDate(year: 1977, month: 5, day: 19, hour: 12, minute: 0))
    }

    /// The Sun's residual fitted as in `SkyTests`: an offset at the anchor, a drift, and the
    /// eccentre's yearly term.
    static func sunFit(_ options: ReconstructionOptions) -> (offset: Double, drift: Double) {
        var x: [[Double]] = [], y: [Double] = []
        for row in rows {
            let sun = Sun(at: row.moment, options: options)
            let years = (row.moment.julianDay - anchorDate.julianDay).doubleValue / 365.25
            let m = sun.anomalyTurns.doubleValue * 2 * .pi
            x.append([1, years, sin(m), cos(m)])
            y.append(SkyTests.difference(sun.longitude, row.sun))
        }
        let c = SkyTests.fit(x, y)
        return (c[0], c[1])
    }

    /// Re-anchored, the mean Sun is as far off as at the epoch, 0.22° short
    /// (`SkyTests/sunStartsAQuarterDegreeBehind`), give or take the part of a calendar hole the
    /// Date pointer couldn't move by; and it drifts at the same rate as then, from the same
    /// 365¼-day year. Faithful, it is about 17° behind.
    @Test func sunIsAsRightAsAtTheEpoch() {
        let geared = MainDrive.turns(at: Self.anchorDate).doubleValue * 360
        let rounding = Double(Self.anchor.dateHoles) * 360 / 365 - (Self.anchor.sky.meanSun - geared)
        let fit = Self.sunFit(Self.reanchored)
        #expect(abs(fit.offset - (SkyTests.sunFit.offset + rounding)) < 0.05)
        let rate = 36000.76983 + 2 * 0.0003032 * Self.centuries  // [M1998 ch.25]
        #expect(abs(fit.drift - (360 - rate / 100)) < 0.001)
        #expect(Self.sunFit(.standard).offset < -15)
    }

    /// The Moon's residual fitted as in `SkyTests`, with the anchor as the time origin.
    static func moonFit(_ rows: [SkyTests.Row], from origin: Moment, _ options: ReconstructionOptions) -> (offset: Double, anomaly: Double) {
        var x: [[Double]] = [], y: [Double] = []
        for row in rows {
            let sun = Sun(at: row.moment, options: options), moon = Moon(at: row.moment, options: options)
            let years = (row.moment.julianDay - origin.julianDay).doubleValue / 365.25
            let a = moon.anomalyTurns.doubleValue * 2 * .pi
            let d = (moon.meanLongitude - sun.meanLongitude).doubleValue * SkyTests.degree
            let s = sun.anomalyTurns.doubleValue * 2 * .pi
            x.append([1, years, sin(a), cos(a), sin(2 * d - a), cos(2 * d - a), sin(2 * d), cos(2 * d),
                      sin(s), cos(s), sin(2 * a), cos(2 * a)])
            y.append(SkyTests.difference(moon.longitude, row.moon))
        }
        let c = SkyTests.fit(x, y)
        return (c[0], hypot(c[2], c[3]))
    }

    /// Re-anchored, the mean Moon is as far off the real one as it was at the epoch (within 0.1°,
    /// chosen: ΔT's uncertainty in 200 BC, 330 s [EM2006], is 0.05° of the Moon's motion), and
    /// its anomaly as nearly in step, give or take half a tooth of k1, at most 6.3° × sin 3.6° ≈
    /// 0.4° more (`SkyTests/moonsAnomalyIsNearlyInStep`), and no nearer than the difference in
    /// the anomaly's size, which re-anchoring can't change: closer, a modern Moon has slipped in
    /// (measured, step 66: 1.16°; with a modern anomaly planted in re-anchored time, 0.001°).
    /// Faithful, it is a hundred degrees behind.
    @Test func moonIsAsRightAsAtTheEpoch() {
        let epoch = Self.moonFit(SkyTests.rows, from: Epoch.moment, .standard)
        let anchored = Self.moonFit(Self.rows, from: Self.anchorDate, Self.reanchored)
        #expect(abs(anchored.offset - epoch.offset) < 0.1)
        #expect(anchored.anomaly < 1.65 + 0.4)
        #expect(anchored.anomaly > 0.25)  // at least 6.57° − 6.29°, as `SkyTests` bounds it
        #expect(abs(Self.moonFit(Self.rows, from: Self.anchorDate, .standard).offset) > 50)
    }

    /// The planets on the anchor date: set exactly, each synodic angle within 0.4° of JPL's
    /// (ModernSky's error, `ModernSkyTests/planetsAtTheEpochMatchJPL`); to the whole tooth,
    /// within half a tooth more. Faithful, each is more than 3° off: Mars 3.7°, Jupiter 15.5°,
    /// Saturn 19.6°, Venus 24.7°, Mercury 69.4°.
    @Test(arguments: Planet.Name.allCases) func planetsAreRightOnTheAnchorDate(_ name: Planet.Name) {
        let row = PlanetSkyTests.rows.first { $0.julianDay == 2_443_283.0 }!
        let sky = row.planets[name]! - row.earth
        let exact = ReconstructionOptions(planetCalibration: .exact, time: .reanchored(Self.anchor))
        let step = 360 / Double(Planet.Train.of(name).teeth[4])
        #expect(abs(SkyTests.difference(Planet(name, at: Self.anchorDate, options: exact).synodicAngle, sky)) < 0.4)
        #expect(abs(SkyTests.difference(Planet(name, at: Self.anchorDate, options: Self.reanchored).synodicAngle, sky)) < step / 2 + 0.4)
        #expect(abs(SkyTests.difference(Planet(name, at: Self.anchorDate).synodicAngle, sky)) > 3)
    }
}
