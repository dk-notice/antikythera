import Foundation
import Testing
@testable import Mechanism

/// The true Sun and the Moon against the real sky: JPL Horizons' DE441 longitudes for 205–150 BC,
/// every 2 days, fetched once by `scripts/fetch-sky.py` into `Data/jpl-sun-moon.csv` [JPL].
///
/// Each test is two-sided: the mechanism must be wrong in exactly its known ways, no more and no
/// less, so a modern ephemeris slipped into the model fails as surely as a broken train (CLAUDE.md,
/// "Testing in this project"). The residual (mechanism minus sky) is fitted by least squares to
/// the errors the mechanism is known to make, and each fitted size is compared with the size
/// computed from the mechanism's numbers and the modern theory [M1998 ch.25, ch.47]. The
/// tolerances are chosen: wide enough for the small terms the fit leaves out, narrow enough that
/// a missing or doubled error fails. Each test says why its width, and what it would catch.
@Suite struct SkyTests {
    struct Row { let moment: Moment; let sun: Double; let moon: Double }

    static let rows: [Row] = {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Data/jpl-sun-moon.csv")
        guard let text = try? String(contentsOf: file, encoding: .utf8) else { return [] }
        return text.split(whereSeparator: \.isNewline).dropFirst().map { line in
            let f = line.split(separator: ",")
            let jd = Fraction(Int128((Double(f[0])! * 10).rounded()), 10)
            return Row(moment: Moment(julianDay: jd), sun: Double(f[1])!, moon: Double(f[2])!)
        }
    }()

    static let degree = Double.pi / 180
    /// The middle of the data, 177 BC, in Julian centuries from J2000, for the modern theory's
    /// slowly changing coefficients.
    static let centuries = (177.5 + 1999.0) / -100

    /// The Sun: an offset at the epoch, a drift from the 365¼-day year, and a yearly term from
    /// Hipparchos' eccentricity being larger than the real one (`yearly`, on the sine of the
    /// anomaly) and from his apogee being where the real one was or not (`yearlyCosine`).
    /// `meanYears` is the data's middle, in years after the epoch.
    struct SunFit { let offset, drift, yearly, yearlyCosine, meanYears, largest: Double }

    static let sunFit: SunFit = {
        var x: [[Double]] = [], y: [Double] = [], allYears = 0.0
        for row in rows {
            let sun = Sun(at: row.moment)
            let years = (row.moment.julianDay - Epoch.moment.julianDay).doubleValue / 365.25
            let m = sun.anomalyTurns.doubleValue * 2 * .pi
            x.append([1, years, sin(m), cos(m)])
            y.append(difference(sun.longitude, row.sun))
            allYears += years
        }
        let c = fit(x, y)
        return SunFit(offset: c[0], drift: c[1], yearly: c[2], yearlyCosine: c[3],
                      meanYears: allYears / Double(rows.count), largest: y.map(abs).max()!)
    }()

    @Test func dataIsThere() {
        #expect(Self.rows.count > 10_000, "Data/jpl-sun-moon.csv missing or unreadable: run scripts/fetch-sky.py")
    }

    /// At the epoch the mean Sun is 0.22° short of the sky's: 46.53° in the model, 46.75° by
    /// ephemeris [F2014-SI Note S5]. 0.03°: the published values are rounded to 0.01°, and the
    /// fitted offset also takes in the average of the small terms; a start one calendar hole off
    /// (0.99°) would fail.
    @Test func sunStartsAQuarterDegreeBehind() {
        #expect(abs(Self.sunFit.offset - (46.53 - 46.75)) < 0.03)
    }

    /// b1 turns once in 365¼ days, the real mean Sun goes round in a tropical year a little
    /// shorter, so the model falls behind: 360° less the Sun's mean motion in a Julian year,
    /// 36000.7698° + 0.0006064° T a century [M1998 ch.25], about −0.0076° a year. 0.0005° a
    /// year is 0.03° over the 55 years, as for the offset; a b1 geared to a 365-day year would
    /// drift 0.25° a year.
    @Test func sunDriftsBehindByTheYearsDifference() {
        let rate = 36000.76983 + 2 * 0.0003032 * Self.centuries  // [M1998 ch.25]
        let expected = 360 - rate / 100
        #expect(abs(Self.sunFit.drift - expected) < 0.0005)
    }

    /// Hipparchos' eccentre swings the Sun ±arcsin(1/24) ≈ ±2.39° a year; the real equation of
    /// center at 177 BC is ±2.02° [M1998 ch.25]. So the model is behind by about 0.37° a quarter
    /// year past apogee and ahead by as much a quarter year before it. 0.03°: the fit's sine term
    /// also takes in a little of the second harmonic, 0.02° [M1998 ch.25]; an eccentricity of
    /// 1/25 instead of 1/24 would be 0.1° off.
    @Test func sunsYearlySwingIsHipparchos() {
        let model = -(1.0 / 24) / Self.degree  // first harmonic of the eccentre, degrees
        let real = -(1.914602 - 0.004817 * Self.centuries)  // [M1998 ch.25], seen from apogee
        #expect(abs(Self.sunFit.yearly - (model - real)) < 0.03)
    }

    /// The apogee, the direction where the Sun moves slowest: the model puts it at Hipparchos'
    /// 65.5° [Almagest III.4]; the real one in 177 BC was at 102.937° + 1.71954° T +
    /// 0.000457° T² (the Sun's mean longitude less its mean anomaly, plus 180° [M1998 ch.25]),
    /// about 65.7°. The two equations of center differ in phase by the gap between the apogees
    /// plus how far the model's mean Sun lags the real one, which shows as the fit's cosine
    /// term; taking the real apogee and the lag back out leaves the model's own apogee, measured
    /// against the sky. The fit finds it within 0.02°; 0.1° catches a half-degree slip (Gemini 5°
    /// or 6° instead of 5½°) or a modern apogee slipped in.
    @Test func sunsApogeeIsHipparchos() {
        let fit = Self.sunFit
        let t = Self.centuries
        let realApogee = 102.93735 + 1.71954 * t + 0.0004569 * t * t  // [M1998 ch.25]
        let lag = -(fit.offset + fit.drift * fit.meanYears)  // the model's mean Sun behind the sky's
        let model = (1.0 / 24) / Self.degree  // the eccentre's first harmonic, degrees
        let phase = atan2(fit.yearlyCosine, fit.yearly + model) / Self.degree
        let measured = realApogee + phase - lag
        #expect(abs(measured - 65.5) < 0.1, "the model's apogee, measured against the sky: \(measured)°")
    }

    /// Never farther from the sky than the three parts together: the offset, 55 years of drift,
    /// and the yearly swing, plus 0.1° for the small terms [M1998 ch.25]. And at least 0.5°,
    /// more than the yearly swing alone.
    @Test func sunIsNeverFartherThanItsKnownErrors() {
        let bound = 0.22 + 0.0076 * 55 + 0.37 + 0.1
        #expect(Self.sunFit.largest < bound)
        #expect(Self.sunFit.largest > 0.5)  // the model is no ephemeris
    }

    /// The Moon: a drift of its mean motion, the anomaly's phase and size, and the terms of the
    /// real Moon's motion the gearing leaves out.
    struct MoonFit { let drift, anomaly, evection, variation, annual, secondHarmonic, leftover, largest: Double }

    static let moonFit: MoonFit = {
        var x: [[Double]] = [], y: [Double] = []
        for row in rows {
            let sun = Sun(at: row.moment), moon = Moon(at: row.moment)
            let years = (row.moment.julianDay - Epoch.moment.julianDay).doubleValue / 365.25
            // Angles from the mechanism's own mean motions: the Moon's anomaly from apogee, the
            // mean elongation, the Sun's anomaly from apogee.
            let a = moon.anomalyTurns.doubleValue * 2 * .pi
            let d = (moon.meanLongitude - sun.meanLongitude).doubleValue * degree
            let s = sun.anomalyTurns.doubleValue * 2 * .pi
            x.append([1, years, sin(a), cos(a), sin(2 * d - a), cos(2 * d - a), sin(2 * d), cos(2 * d),
                      sin(s), cos(s), sin(2 * a), cos(2 * a)])
            y.append(difference(moon.longitude, row.moon))
        }
        let c = fit(x, y)
        let leftover = zip(x, y).map { row, value in value - zip(row, c).map(*).reduce(0, +) }
        let rms = sqrt(leftover.map { $0 * $0 }.reduce(0, +) / Double(leftover.count))
        return MoonFit(drift: c[1], anomaly: hypot(c[2], c[3]), evection: c[4], variation: c[6], annual: c[8],
                       secondHarmonic: c[10], leftover: rms, largest: y.map(abs).max()!)
    }()

    /// 254 turns in 19 years of 365¼ days against the real Moon's mean motion, 481267.8812° a
    /// Julian century [M1998 ch.47]: the mean Moon falls behind about 0.047° a year. 0.003° a
    /// year, a sixteenth of the drift: the fitted drift also takes in some of the anomaly's slow
    /// slip; a Moon on the sky's mean motion would fail.
    @Test func moonDriftsBehindByItsPeriodRelation() {
        let expected = 254.0 / 19 * 360 - 481267.88123421 / 100  // [M1998 ch.47]
        #expect(abs(Self.moonFit.drift - expected) < 0.003)
    }

    /// The pin-and-slot models only the equation of center. The real Moon also has evection,
    /// 1.274° sin(2D − M′), variation, 0.658° sin 2D, and the annual equation, −0.186° sin M
    /// [M1998 ch.47], which the model leaves out: they show in the residual at full size. (The
    /// angles are taken from apogee here, from perigee in Meeus, which flips the signs of the
    /// terms in one anomaly.) Each within about 5% of its size, at least 0.03°: a term
    /// the model had, rather than missed, would be off by its full size.
    @Test func moonMissesEvectionVariationAndTheAnnualEquation() {
        #expect(abs(Self.moonFit.evection - 1.274) < 0.06)
        #expect(abs(Self.moonFit.variation - -0.658) < 0.03)
        #expect(abs(Self.moonFit.annual - -0.186) < 0.03)
    }

    /// The pin-and-slot's own second harmonic, e²/2 with e = 1.1/9.6, is 0.376°; the real Moon's is
    /// 0.214° [M1998 ch.47]: the model is 0.16° too large. 0.03°, as for the annual equation;
    /// a pin-and-slot with the real Moon's eccentricity would be 0.16° off.
    @Test func moonsSecondHarmonicIsThePinAndSlots() {
        let e = PinAndSlot.eccentricity.doubleValue
        let expected = e * e / 2 / Self.degree - 0.213618  // [M1998 ch.47]
        #expect(abs(Self.moonFit.secondHarmonic - expected) < 0.03)
    }

    /// The anomaly's first harmonic: the pin-and-slot's 6.57° against the real 6.29° [M1998 ch.47],
    /// with its phase set by the Moon at apogee at FM1 [F2014]. F2014 found FM1 within 2% of the
    /// Moon's smallest size, and the anomaly slips about 2.8° a Saros (docs/research.md, "The
    /// mechanism's built-in errors"): a phase up to 15° off leaves at most 6.3° × sin 15° ≈ 1.6°
    /// (chosen bound).
    @Test func moonsAnomalyIsNearlyInStep() {
        #expect(Self.moonFit.anomaly < 1.65)
        #expect(Self.moonFit.anomaly > 0.25)  // at least the difference in size, 6.57° − 6.29°
    }

    /// With those parts taken out, what remains is the real Moon's smaller terms, each 0.11° or
    /// less [M1998 ch.47]: about 0.2° rms. Under 0.3°: an error the fit leaves out, of 0.42°
    /// (0.3° × √2) or more, would fail it. And the residual as a whole is never larger than the parts' sizes
    /// added up, each at the most its own test allows: 55 years of the expected drift, a 0.2°
    /// start (chosen, as the Sun's 0.22°), the anomaly's 1.65° bound, the three left-out terms,
    /// the second harmonic's excess, and four times the leftover's bound. None comes from the fit
    /// itself, so the bound can fail on its own. And more than 2°, the left-out evection and
    /// variation together.
    @Test func moonIsWrongOnlyInThoseWays() {
        let fit = Self.moonFit
        #expect(fit.leftover < 0.3)
        let drift = 481267.88123421 / 100 - 254.0 / 19 * 360  // [M1998 ch.47], as above
        let bound = drift * 55 + 0.2 + 1.65 + 1.274 + 0.658 + 0.186 + 0.16 + 4 * 0.3
        #expect(fit.largest < bound)
        #expect(fit.largest > 2)  // the model is no ephemeris
    }

    // MARK: Helpers

    /// a − b in degrees, in −180 ..< 180.
    static func difference(_ a: Double, _ b: Double) -> Double {
        let d = (a - b).truncatingRemainder(dividingBy: 360)
        return d >= 180 ? d - 360 : d < -180 ? d + 360 : d
    }

    /// Least squares: the coefficients of the columns of `x` that best give `y`, by the normal
    /// equations solved with Gauss–Jordan elimination.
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
