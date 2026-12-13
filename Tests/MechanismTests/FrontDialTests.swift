import Foundation
import Testing
@testable import Mechanism

/// The front dial as engraved and as it turns (docs/features/front-dial.md): the scales' marks and
/// names where the zodiac and the Egyptian year put them, the ring's peg always in a hole, and
/// each pointer where the part of Mechanism that computes it says.
@Suite struct FrontDialTests {
    static let origin = PlanePoint(x: 0, y: 0)

    /// The direction of a point on the plate, degrees clockwise from 12 seen from the front.
    static func direction(_ p: PlanePoint) -> Double {
        FrontDials.degrees(atan2(p.x, p.y) * 180 / .pi)
    }

    static func angleApart(_ a: Double, _ b: Double) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(d, 360 - d)
    }

    /// A hair below 0° wraps to 0, not to 360: 360 − 1e-14 rounds to 360 as a double (fresh-eyes
    /// review, step 14).
    @Test func degreesStayBelow360() {
        #expect(FrontDials.degrees(-1e-14) == 0)
        #expect(FrontDials.degrees(-90) == 270)
        #expect(FrontDials.degrees(720) == 0)
    }

    /// 360 lines and the groove; a divider right across the scale at each sign's start, at the
    /// longitude's place on the plate; every other degree a 3 mm stroke from the scale's inner
    /// edge, by the cutout, as the groove along the strokes' exterior ends puts it
    /// [IAM2016 §3 (2), n.7].
    @Test func zodiacHasADividerPerSignAndAStrokePerDegree() {
        let lines = FrontDialLayout.zodiacLines()
        #expect(lines.count == 361)
        let zodiac = FrontLayout.ring("zodiac")
        for degree in 0..<360 {
            let line = lines[degree]
            let expected = FrontLayout.direction(ofLongitude: Fraction(degree)).doubleValue
            #expect(Self.angleApart(Self.direction(line[0]), expected) < 1e-9)
            #expect(abs(line[0].distance(to: Self.origin) - zodiac.innerRadius) < 1e-9)
            let length = line[0].distance(to: line[1])
            #expect(abs(length - (degree.isMultiple(of: 30) ? zodiac.outerRadius - zodiac.innerRadius : 3.0)) < 1e-9, "\(degree)°")
        }
    }

    /// 365 lines and the groove; Thoth 1 straight up on the unturned ring; a divider at the start of
    /// each of the twelve 30-day months and of the five added days, so the last sector is 5 days
    /// [IAM2016 §3 (2)].
    @Test func calendarHasTwelveThirtyDayMonthsAndFiveAddedDays() {
        let lines = FrontDialLayout.calendarLines()
        #expect(lines.count == 366)
        let dividers = (0..<365).filter { lines[$0][0].distance(to: lines[$0][1]) > 4 }
        #expect(dividers == (0...12).map { $0 * 30 })
        #expect(Self.angleApart(Self.direction(lines[0][0]), 0) < 1e-9)
        #expect(Self.angleApart(Self.direction(lines[360][0]), 360.0 * 360 / 365) < 1e-9)
        for day in 0..<365 where !dividers.contains(day) {
            #expect(abs(lines[day][0].distance(to: lines[day][1]) - 2.9) < 1e-9, "day \(day): 3 mm less the ring's play")
        }
    }

    /// Each sign's name in the middle of its sign, each month's in the middle of its 30 days,
    /// inside its own scale, in Greek capitals; Χηλαί for Libra, as on Fragment C [IAM2016 §3].
    @Test func namesStandInTheMiddleOfTheirSectors() {
        let signs = FrontDialLayout.signLettering()
        #expect(signs.map(\.text) == FrontDialLayout.signNames && signs[6].text == "ΧΗΛΑΙ")
        for (k, sign) in signs.enumerated() {
            #expect(Self.angleApart(sign.upDegrees, FrontLayout.direction(ofLongitude: Fraction(30 * k + 15)).doubleValue) < 1e-9)
            let r = sign.radius!
            #expect(r - 0.9 > FrontLayout.zodiacInner + FrontDialLayout.strokeLength && r + 0.9 < FrontLayout.calendarInner)
        }
        let months = FrontDialLayout.monthLettering()
        #expect(months.count == 12 && months[8].text == "ΠΑΧΩΝ" && months[9].text == "ΠΑΥΝΙ" && months[10].text == "ΕΠΕΙΦ")
        for (k, month) in months.enumerated() {
            #expect(abs(month.upDegrees - Double(30 * k + 15) * 360 / 365) < 1e-9)
            let r = month.radius!
            #expect(r - 0.9 > FrontLayout.calendarInner + FrontDialLayout.strokeLength && r + 0.9 < FrontLayout.dialRadius)
        }
    }

    /// 365 holes a day mark apart on the circle of holes; at any moment, before and after leap
    /// steps and in manual, the ring's peg sits on one of them, and a step moves it back exactly
    /// one hole.
    @Test func pegAlwaysSitsInAHole() throws {
        let holes = FrontDialLayout.holeDegrees()
        #expect(holes.count == 365)
        for (a, b) in zip(holes, holes.dropFirst()) { #expect(abs(b - a - 360.0 / 365) < 1e-9) }
        func pegHole(_ moment: Moment, _ options: ReconstructionOptions = .standard) -> Int? {
            let peg = FrontDials(at: moment, options: options).calendarRing
            return holes.firstIndex { Self.angleApart($0, peg) < 1e-6 }
        }
        for days in stride(from: -40_000, through: 40_000, by: 997) {
            #expect(pegHole(Epoch.moment.adding(days: Fraction(days))) != nil, "\(days) days from the epoch")
        }
        let step = CalendarRing.firstStep
        let before = try #require(pegHole(step.adding(days: Fraction(-1, 10)))), after = try #require(pegHole(step.adding(days: Fraction(1, 10))))
        #expect((before - after + 365) % 365 == 1, "back one hole: anticlockwise")
        let manual = ReconstructionOptions(leapStep: .manual(lastStep: Epoch.moment))
        #expect(pegHole(step.adding(days: Fraction(400)), manual) != nil)
    }

    /// The 354 ring: 354 holes a mark apart, the peg always in one, and the lunar-day pointer
    /// against the turned ring's marks reading what `LunarRing` reads; no lunar-day pointer with
    /// the 365 ring.
    @Test func lunarRingSitsInAHoleAndIsRead() throws {
        let lunar = ReconstructionOptions(calendarRing: .lunar354)
        let holes = FrontDialLayout.holeDegrees(.lunar354)
        #expect(holes.count == 354)
        for (a, b) in zip(holes, holes.dropFirst()) { #expect(abs(b - a - 360.0 / 354) < 1e-9) }
        #expect(FrontDialLayout.calendarLines(.lunar354).count == 355)  // 354 marks and the groove
        let months = FrontDialLayout.monthLettering(.lunar354)
        #expect(abs(months[1].upDegrees - (30 + 29.0 / 2) * 360 / 354) < 1e-9)
        for days in stride(from: -40_000, through: 40_000, by: 997) {
            let moment = Epoch.moment.adding(days: Fraction(days))
            let dials = FrontDials(at: moment, options: lunar)
            #expect(holes.contains { Self.angleApart($0, dials.calendarRing) < 1e-6 }, "\(days) days from the epoch")
            let pointer = try #require(dials.lunarDayPointer)
            let marks = FrontDials.degrees(pointer - dials.calendarRing) * 354 / 360
            let reading = LunarRing(at: moment, options: lunar).reading.doubleValue
            #expect(abs(marks - reading) < 1e-6 || abs(abs(marks - reading) - 354) < 1e-6, "\(days) days")
            #expect(dials.datePointer == FrontDials(at: moment).datePointer)
            #expect(FrontDials(at: moment).lunarDayPointer == nil)
        }
    }

    /// Each pointer where Mechanism puts it: the Date pointer on the mean Sun, the Sun's on the true
    /// Sun, the Moon's on the Moon's longitude, the sphere turned by the phase.
    @Test func pointersFollowTheMechanism() {
        for days in stride(from: -30_000, through: 30_000, by: 1_237) {
            let moment = Epoch.moment.adding(days: Fraction(days))
            let dials = FrontDials(at: moment)
            #expect(Self.angleApart(dials.datePointer, BackDials(at: moment).meanSunLongitude.doubleValue) < 1e-9)
            #expect(Self.angleApart(dials.sunPointer, Sun(at: moment).longitude) < 1e-9)
            #expect(Self.angleApart(dials.moonPointer, Moon(at: moment).longitude) < 1e-9)
            #expect(dials.moonPhase == Moon(at: moment).phase)
        }
        let carman = ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)))
        let moment = Epoch.moment.adding(days: Fraction(7))
        #expect(FrontDials(at: moment, options: carman).moonPhase == Moon(at: moment, options: carman).phase)
        #expect(FrontDials(at: moment, options: carman).moonPhase != FrontDials(at: moment).moonPhase)
    }

    /// What the Date pointer shows against the turned ring's marks is the Egyptian date
    /// `CalendarRing` reads, with the automatic step and in manual with steps due.
    @Test func datePointerReadsTheRingsDate() {
        let manual = ReconstructionOptions(leapStep: .manual(lastStep: Epoch.moment))
        for options in [ReconstructionOptions.standard, manual] {
            for days in stride(from: 0, through: 6_000, by: 173) {
                let moment = Epoch.moment.adding(days: Fraction(days))
                let dials = FrontDials(at: moment, options: options)
                let marks = FrontDials.degrees(dials.datePointer - dials.calendarRing) * 365 / 360
                let reading = CalendarRing(at: moment, options: options).reading.doubleValue
                #expect(abs(marks - reading) < 1e-6 || abs(abs(marks - reading) - 365) < 1e-6, "\(days) days")
            }
        }
    }

    /// The pointers' tips reach their scales: the Date pointer over the calendar's strokes, the
    /// Sun's to the zodiac's boundary, not over the calendar, and the Moon's onto the zodiac's
    /// degree strokes, 68.7 mm out [FJ2012 §2.8] (step 42). The Sun's pointer starts inside its
    /// sphere and rays, outside the Moon phase cylinder.
    @Test func pointersReachTheirScales() {
        #expect(FrontDialLayout.datePointer.to > FrontLayout.calendarInner + 2)
        let sun = FrontDialLayout.sunPointer, moon = FrontDialLayout.moonPointer
        #expect(sun.to > FrontLayout.calendarInner - FrontDialLayout.strokeLength + 2 && sun.to < FrontLayout.calendarInner)
        #expect(sun.from < FrontDialLayout.sunSphereRadiusOut - FrontDialLayout.sunRaysTip && sun.from > FrontDialLayout.moonCylinderRadius)
        #expect(moon.to == 68.7)
        #expect(moon.to > FrontLayout.zodiacInner + 1 && moon.to < FrontLayout.zodiacInner + FrontDialLayout.strokeLength)
        #expect(FrontDialLayout.datePointer.from > FrontLayout.ring("date").innerRadius)
        // The sphere's hole stays on the Moon phase cylinder's disc.
        #expect(FrontDialLayout.moonSphereRadiusOut + FrontDialLayout.moonSphereHoleDiameter / 2 <= FrontDialLayout.moonCylinderRadius)
    }

    /// The eclipse-limit triangles on the true Sun's ring, in its pointer's frame: at 20 and 7 of
    /// the Eclipse Year Model's 446 units either side, the glyphs' own limits (`EclipseGlyphs`),
    /// so about 16.1° and 5.65°; each with its tip at its limit, pointing at the center, its base
    /// on the ring, the whole triangle on the ring and counterclockwise.
    @Test func eclipseLimitTrianglesMarkTheGlyphsLimits() {
        let unit = 360.0 / 446
        let expected = [-20 * unit, -7 * unit, 7 * unit, 20 * unit]
        #expect(zip(FrontDialLayout.eclipseLimits.map(\.degrees), expected).allSatisfy { abs($0 - $1) < 1e-12 })
        #expect(abs(expected[3] - 16.143) < 0.001 && abs(expected[2] - 5.650) < 0.001)
        let sun = FrontLayout.ring("sun")
        for (triangle, limit) in zip(FrontDialLayout.eclipseLimitTriangles(), FrontDialLayout.eclipseLimits) {
            #expect(triangle.count == 3)
            let (a, tip, b) = (triangle[0], triangle[1], triangle[2])
            #expect(Self.angleApart(Self.direction(tip), limit.degrees) < 1e-9)
            #expect(Self.angleApart((Self.direction(a) + Self.direction(b)) / 2, limit.degrees) < 1e-9)
            let r = [a, tip, b].map { hypot($0.x, $0.y) }
            #expect(r[1] < r[0] - 1 && abs(r[0] - r[2]) < 1e-9)
            #expect(r.allSatisfy { $0 > sun.innerRadius && $0 < sun.outerRadius })
            let area = ((tip.x - a.x) * (b.y - a.y) - (tip.y - a.y) * (b.x - a.x)) / 2
            #expect(area > 0)
        }
    }

    /// Each planet's stones on the middle of its ring, inside it with room to spare; an opposition
    /// stone only for Mars, Jupiter and Saturn, which come to opposition [F2021-SI Fig. S24].
    @Test func stonesFitTheirRings() {
        for planet in Planet.Name.allCases {
            let ring = FrontLayout.ring(planet.rawValue)
            let out = FrontDialLayout.stoneRadiusOut(planet)
            #expect(out - FrontDialLayout.stoneDiameter / 2 > ring.innerRadius + 0.3)
            #expect(out + FrontDialLayout.stoneDiameter / 2 < ring.outerRadius - 0.3)
        }
        #expect(Planet.Name.allCases.filter(FrontDialLayout.hasOppositionStone) == [.mars, .jupiter, .saturn])
    }

    /// The Dragon Hand passes over the true Sun's ring, where the triangles are, and reaches the
    /// zodiac's degree strokes at both ends, as far as the Moon pointer (step 42; until then it
    /// ended on the Sun's ring).
    @Test func dragonHandReachesTheZodiac() {
        #expect(FrontDialLayout.dragonHand.to > FrontLayout.ring("sun").outerRadius)
        #expect(FrontDialLayout.dragonHand.to == FrontDialLayout.moonPointer.to)
    }

    /// The Sun's rays stand round the golden sphere, which leaves a collar of them showing, and
    /// reach over the rings next to the Sun's own, Venus's and Mars's, as [F2021 Fig. 7] draws
    /// them, no further (they pass above those rings' stones, in the pointer's layer:
    /// `FrontDialStackTests`).
    @Test func sunRaysStandRoundTheSphere() {
        typealias L = FrontDialLayout
        #expect(L.sunRaysRoot > L.sunSphereDiameter / 2 && L.sunRaysTip > L.sunRaysRoot + 1)
        let venus = FrontLayout.ring("venus"), mars = FrontLayout.ring("mars")
        #expect(L.sunSphereRadiusOut - L.sunRaysTip > venus.innerRadius && L.sunSphereRadiusOut - L.sunRaysTip < venus.outerRadius)
        #expect(L.sunSphereRadiusOut + L.sunRaysTip < mars.outerRadius && L.sunSphereRadiusOut + L.sunRaysTip > mars.innerRadius)
    }
}
