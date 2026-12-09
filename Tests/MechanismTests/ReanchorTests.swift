import Foundation
import Testing
@testable import Mechanism
import ModernSky

/// Re-anchoring (`Reanchor`): on the anchor date every output reads the sky's mean motion since
/// the epoch, the planets their places that day, within what whole holes and whole teeth allow;
/// the Egyptian date and everything faithful stay as they were.
@Suite struct ReanchorTests {
    /// The re-anchoring for a date, from ModernSky, as the App's `Anchoring` makes it.
    static func reanchor(at moment: Moment) -> Reanchor {
        let motion = SkyMotion(fromJulianDayUT: Epoch.moment.julianDay.doubleValue, toJulianDayUT: moment.julianDay.doubleValue)
        let planets = Dictionary(uniqueKeysWithValues: Planet.Name.allCases.map { name in
            let place = motion.planets[PlanetOrbits.Body(rawValue: name.rawValue)!]!
            return (name, Planet.Calibration.Place(synodicAngle: place.synodicAngle, longitude: place.longitude))
        })
        return Reanchor(at: moment, sky: Reanchor.Sky(meanSun: motion.meanSun, meanMoon: motion.meanMoon,
                                                      moonAnomaly: motion.moonAnomaly, ascendingNode: motion.ascendingNode,
                                                      planets: planets))
    }

    static func options(_ anchor: Reanchor, _ calibration: ReconstructionOptions.PlanetCalibration = .wholeTooth,
                        dragonHand: Bool = true) -> ReconstructionOptions {
        ReconstructionOptions(planetCalibration: calibration, dragonHand: dragonHand, time: .reanchored(anchor))
    }

    static let anchorDate = CalendarDate(year: 2026, month: 12, day: 7, hour: 12, minute: 0)!.moment
    static let anchor = reanchor(at: anchorDate)
    /// A re-anchoring to the same date from fixed numbers (ModernSky's, rounded), for suites that
    /// check what re-anchoring does to the gearing, not the sky: its numbers are literals, so a
    /// change to ModernSky doesn't move it.
    static let fixedAnchor = Reanchor(at: anchorDate, sky: Reanchor.Sky(
        meanSun: 803_009.513, meanMoon: 10_734_847.840, moonAnomaly: 10_644_082.213, ascendingNode: -43_142.562,
        planets: [.mercury: .init(synodicAngle: 133.443, longitude: 241.741),
                  .venus: .init(synodicAngle: 26.699, longitude: 212.109),
                  .mars: .init(synodicAngle: 42.401, longitude: 154.200),
                  .jupiter: .init(synodicAngle: 61.480, longitude: 146.976),
                  .saturn: .init(synodicAngle: 298.013, longitude: 7.853)]))
    static let motion = SkyMotion(fromJulianDayUT: Epoch.moment.julianDay.doubleValue, toJulianDayUT: anchorDate.julianDay.doubleValue)

    /// a − b in degrees, in −180 ..< 180.
    static func difference(_ a: Double, _ b: Double) -> Double { SkyTests.difference(a, b) }

    @Test func faithfulIsTheDefault() {
        #expect(ReconstructionOptions.standard.time == .faithful)
        #expect(ReconstructionOptions.standard.reanchor == nil)
    }

    /// Anchored at the epoch itself, nothing has drifted, so nothing moves: every dial reads as
    /// faithful, at the epoch and 50 years on. The planets are set again to ModernSky's places
    /// rather than JPL's, so their markers may move by the difference, under 0.4°
    /// (`ModernSkyTests/planetsAtTheEpochMatchJPL`); their pin gears stay on the same tooth.
    @Test func anchoredAtTheEpochNothingMoves() {
        let options = Self.options(Self.reanchor(at: Epoch.moment))
        for moment in [Epoch.moment, Epoch.moment.adding(days: Fraction(18_262))] {
            #expect(BackDials(at: moment, options: options) == BackDials(at: moment))
            #expect(Moon(at: moment, options: options) == Moon(at: moment))
            #expect(Sun(at: moment, options: options) == Sun(at: moment))
            #expect(CalendarRing(at: moment, options: options) == CalendarRing(at: moment))
            #expect(DragonHand(at: moment, options: options) == DragonHand(at: moment))
            for name in Planet.Name.allCases {
                let anchored = Planet(name, at: moment, options: options), faithful = Planet(name, at: moment)
                #expect(abs(Self.difference(anchored.synodicAngle, faithful.synodicAngle)) < 1e-9, "\(name)")
                #expect(abs(Self.difference(anchored.longitude, faithful.longitude)) < 0.4, "\(name)")
            }
        }
    }

    /// On the anchor date the mean Sun reads the epoch's 46.53° plus the real Sun's mean motion
    /// since, to the nearest whole calendar hole (within half of 360/365°).
    @Test func meanSunReadsTheSkysMotionToTheNearestHole() {
        let sun = BackDials(at: Self.anchorDate, options: Self.options(Self.anchor)).meanSunLongitude.doubleValue
        #expect(abs(Self.difference(sun, Epoch.meanSunLongitude.doubleValue + Self.motion.meanSun)) <= 180.0 / 365 + 1e-9)
        #expect(Self.anchor.dateHoles == 17)  // the Date pointer's drift by AD 2026, 17 days
    }

    /// The Date pointer and the calendar ring move together by whole holes, so the Egyptian date
    /// read is the faithful one, and the ring's peg still sits in a hole.
    @Test func egyptianDateIsUnchanged() {
        let options = Self.options(Self.anchor)
        for days in [0, 100, 1_000, -5_000] {
            let moment = Self.anchorDate.adding(days: Fraction(days))
            let anchored = CalendarRing(at: moment, options: options), faithful = CalendarRing(at: moment)
            #expect(anchored.reading == faithful.reading)
            #expect(anchored.start == (faithful.start + Fraction(17)).modulo(Fraction(365)))
            let dials = FrontDials(at: moment, options: options), plain = FrontDials(at: moment)
            #expect(abs(Self.difference(dials.datePointer, plain.datePointer + 17 * 360.0 / 365)) < 1e-9)
        }
    }

    /// The back dials count the real months since the epoch: the Metonic and Saros pointers move
    /// on by the Moon's mean motion past the Sun's, less what the gearing turned (within a second).
    @Test func backDialsCountTheRealMonths() {
        let anchored = BackDials(at: Self.anchorDate, options: Self.options(Self.anchor)), faithful = BackDials(at: Self.anchorDate)
        let realMonths = (Self.motion.meanMoon - Self.motion.meanSun) / 360
        let gearedMonths = (MainDrive.turns(at: Self.anchorDate) * Epoch.monthsPerYear).doubleValue
        let expected = realMonths - gearedMonths  // about a week of months
        for (a, f, cells) in [(anchored.metonicCell, faithful.metonicCell, 235.0), (anchored.sarosCell, faithful.sarosCell, 223.0)] {
            var moved = (a - f).doubleValue
            if moved < -cells / 2 { moved += cells }
            #expect(abs(moved - expected) < 1e-5)
        }
        #expect(expected > 0.2 && expected < 0.3)  // 7.2 days: the mechanism's months are 22.6 s too long
    }

    /// The Moon's mean longitude reads the epoch's plus the real mean Moon's motion; its anomaly
    /// the real anomaly's motion to the nearest tooth of k1 (half of 1/50 of a turn).
    @Test func moonReadsTheSkysMotion() {
        let moon = Moon(at: Self.anchorDate, options: Self.options(Self.anchor))
        #expect(abs(Self.difference(moon.meanLongitude.doubleValue, Epoch.moonLongitude.doubleValue + Self.motion.meanMoon)) < 1e-3)
        let anomaly = moon.anomalyTurns.doubleValue * 360
        #expect(abs(Self.difference(anomaly, Epoch.lunarAnomalyTurns.doubleValue * 360 + Self.motion.moonAnomaly)) <= 3.6 + 1e-3)
    }

    /// The Dragon Hand reads its epoch setting plus the real node's motion.
    @Test func dragonHandReadsTheSkysMotion() {
        let hand = DragonHand(at: Self.anchorDate, options: Self.options(Self.anchor))
        #expect(abs(Self.difference(hand.ascendingNode, DragonHand.ascendingNodeAtEpoch.doubleValue + Self.motion.ascendingNode)) < 1e-3)
    }

    /// Calibrated exactly, each planet's ring reads its real place on the anchor date, and its
    /// synodic angle the real one; to the whole tooth, the synodic angle is within half a tooth of
    /// the pin gear (`Planet.Calibration`) and the ring still reads the real place.
    @Test(arguments: Planet.Name.allCases) func planetsAreSetToTheirPlacesThatDay(_ name: Planet.Name) {
        let place = Self.anchor.sky.planets[name]!
        let exact = Planet(name, at: Self.anchorDate, options: Self.options(Self.anchor, .exact))
        #expect(abs(Self.difference(exact.synodicAngle, place.synodicAngle)) < 1e-6)
        #expect(abs(Self.difference(exact.longitude, place.longitude)) < 1e-6)
        let tooth = Planet(name, at: Self.anchorDate, options: Self.options(Self.anchor))
        let step = 360 / Double(Planet.Train.of(name).teeth[4])
        #expect(abs(Self.difference(tooth.synodicAngle, place.synodicAngle)) <= step / 2 + 1e-6)
        #expect(abs(Self.difference(tooth.longitude, place.longitude)) < 1e-6)
        // The pin gear moved by whole teeth from where the epoch's setting turned it.
        let moved = Self.difference(tooth.synodicAngle, Planet(name, at: Self.anchorDate).synodicAngle) / step
        #expect(abs(moved - moved.rounded()) < 1e-6)
    }

    /// Re-anchored, k1 is put back on e5 by whole teeth, so the Moon's train still meshes and
    /// the pin stays in k2's slot; b3 turns with the re-anchored anomaly, and the Moon pointer,
    /// set on its arbor, stands a fixed angle off it. The true Sun's pointer stands a fixed angle
    /// off its follower, as faithfully.
    @Test func gearingStaysMeshedAndPointersStayOnTheirArbors() {
        let options = Self.options(Self.anchor)
        let k1Tooth = 2 * Double.pi / Double(GearSpec.back("k1")!.teeth)
        var b3Offsets: [Double] = [], sunOffsets: [Double] = []
        for days in stride(from: -4_000, through: 4_000, by: 97) {
            let moment = Self.anchorDate.adding(days: Fraction(days))
            let teeth = (BackGearAngles.angle(of: "k1", at: moment, options: options) - BackGearAngles.angle(of: "k1", at: moment)) / k1Tooth
            #expect(abs(teeth - teeth.rounded()) < 1e-6, "k1 moved by part of a tooth")
            let pin = LunarTable.pin(at: moment, options: options), k2 = LunarTable.center(of: "k2", at: moment)
            let slot = LunarTable.slotDirection(at: moment, options: options)
            let across = (pin.x - k2.x) * cos(slot) - (pin.y - k2.y) * sin(slot)
            #expect(abs(across) < 1e-6, "the pin left k2's slot")
            let b3 = BackGearAngles.angle(of: "b3", at: moment, options: options) * 180 / .pi
            b3Offsets.append(FrontDials.degrees(FrontDials(at: moment, options: options).moonPointer - b3))
            sunOffsets.append(FrontDials.degrees(FrontGearAngles.trueSunFollower(at: moment) - FrontDials(at: moment, options: options).sunPointer))
        }
        for offsets in [b3Offsets, sunOffsets] {
            let spread = offsets.map { min(abs($0 - offsets[0]), 360 - abs($0 - offsets[0])) }.max()!
            #expect(spread < 1e-6)
        }
    }

    /// Re-anchored, the lunar-day pointer keeps the back dials' months: it points where the
    /// faithful one points the month shift later. Each month is still named by the civil month
    /// its real new moon (the shift earlier) falls in, so the ring agrees with the Egyptian date
    /// beside it (owner, 2026-12-08): three years of months from the anchor date.
    @Test func lunarRingKeepsTheBackDialsMonthsAndTheCivilNames() {
        let options = ReconstructionOptions(calendarRing: .lunar354, time: .reanchored(Self.anchor))
        let shift = Self.anchor.monthShift
        let anchored = LunarRing(at: Self.anchorDate, options: options)
        let faithful = LunarRing(at: Self.anchorDate.adding(days: shift), options: ReconstructionOptions(calendarRing: .lunar354))
        #expect(anchored.pointer == faithful.pointer)
        let first = LunarRing.lunation(at: Self.anchorDate.adding(days: shift))
        for n in first...(first + 37) {
            let newMoon = LunarRing.monthStart(n).adding(days: -shift)
            let civil = EgyptianCalendar.Date(daysIntoYear: EgyptianCalendar.dayOfYear(at: newMoon))
            let ring = LunarRing(at: newMoon.adding(days: Fraction(1)), options: options)
            #expect(ring.month == (civil.month == 13 ? 1 : civil.month), "lunation \(n)")
        }
    }
}
