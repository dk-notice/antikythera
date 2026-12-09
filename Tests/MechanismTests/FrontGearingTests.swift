import Foundation
import Testing
@testable import Mechanism

/// The gearing on b1's front computes what the front dial shows: each pin gear turns at its
/// planet's period relation, the nodes' output at the Dragon Hand's rate, and each follower,
/// worked out from where its pin really is, points where the planet's ring does, give or take a
/// fixed angle, at every date.
@Suite struct FrontGearingTests {
    /// Dates from 500 BC to AD 2100, uneven, so the pins are caught all round their gears.
    static let moments: [Moment] = [Epoch.moment] + (0..<60).map { k in
        Moment(julianDay: CalendarDate("-499-01-01")!.moment.julianDay + Fraction(Int128(k) * 15_873_271, 1000))
    }

    /// Both planet calibrations, each faithful and re-anchored. Re-anchoring re-meshes the pin
    /// gears on the anchor date (`Planet.Calibration`) and sets the rings on their tubes, so each
    /// ring must still stand a fixed angle off its follower or output gear.
    static let settings: [ReconstructionOptions] = [ReconstructionOptions.PlanetCalibration.wholeTooth, .exact].flatMap { calibration in
        [ReconstructionOptions.Time.faithful, .reanchored(ReanchorTests.fixedAnchor)].map {
            ReconstructionOptions(planetCalibration: calibration, time: $0)
        }
    }

    static func name(_ options: ReconstructionOptions) -> String {
        "\(options.planetCalibration)\(options.reanchor == nil ? "" : " re-anchored")"
    }

    /// The pin gear turns, relative to b1, the planet's synodic cycles per year: Mercury 1513/480,
    /// Venus 289/462 [F2021-SI Fig. S21]; the nodes' 48 turns −5/93 a year [F2021-SI p.25].
    @Test func trainsTurnAtTheirPeriodRelations() {
        #expect(FrontGearing.gear("Mercury 20").turnsOnB1 == Fraction(1513, 480))
        #expect(FrontGearing.gear("r1").turnsOnB1 == Fraction(289, 462))
        for planet in [Planet.Name.mercury, .venus] {
            #expect(FrontGearing.gear(FrontGearing.pinGear(planet)!).turnsOnB1 == Planet.Train.of(planet).synodicTurnsPerYear)
        }
        #expect(Fraction(1) + FrontGearing.gear("Nodes output gear 48").turnsOnB1 == DragonHand.turnsPerYear)
        #expect(Fraction(1) + FrontGearing.gear("Nodes output gear 48").turnsOnB1 == Fraction(-5, 93))
    }

    /// A fixed gear stands still at every date.
    @Test func fixedGearsDontTurn() {
        for moment in Self.moments {
            for label in FrontGearing.fixedGears {
                let a = FrontGearAngles.angle(of: label, at: moment)
                #expect(min(a, 2 * .pi - a) < 1e-9, "\(label)")
            }
        }
    }

    /// The follower points at the pin, which the gears turn; the ring's marker is fixed on the
    /// follower's tube, so it must keep the same angle to the follower at every date, with either
    /// calibration, faithful or re-anchored. A wrong ratio, sign, pin distance or pin gear place
    /// would make it wander.
    @Test func followerPointsWhereTheRingDoes() {
        for planet in [Planet.Name.mercury, .venus] {
            for options in Self.settings {
                let offsets = Self.moments.map { moment in
                    let ring = FrontDials(at: moment, options: options).planets[planet]!
                    return FrontDials.degrees(FrontGearAngles.follower(planet, at: moment, options: options) - ring)
                }
                let spread = offsets.map { min(abs($0 - offsets[0]), 360 - abs($0 - offsets[0])) }.max()!
                #expect(spread < 1e-6, "\(planet) \(Self.name(options)): the ring wanders \(spread)° from its follower")
            }
        }
    }

    /// The Dragon Hand is on the 48's tube: it keeps the same angle to the 48 at every date.
    @Test func dragonHandTurnsWithTheNodesOutput() {
        var options = ReconstructionOptions.standard
        options.dragonHand = true
        let offsets = Self.moments.map { moment in
            FrontDials.degrees(FrontGearAngles.angle(of: "Nodes output gear 48", at: moment) * 180 / .pi - FrontDials(at: moment, options: options).dragonHand!)
        }
        let spread = offsets.map { min(abs($0 - offsets[0]), 360 - abs($0 - offsets[0])) }.max()!
        #expect(spread < 1e-6)
    }

    /// The true Sun's 56 keeps one direction in space all year, the period relation (1, 1)
    /// [F2021-SI Fig. S23]: relative to the plate it turns back once a year, as `Sun` has it.
    @Test func trueSunPinGearKeepsItsDirection() {
        #expect(Fraction(1) + FrontGearing.gear("true Sun 56").turnsOnB1 == Sun.pinGearTurnsPerYear)
        let first = FrontGearAngles.angle(of: "true Sun 56", at: Self.moments[0])
        for moment in Self.moments {
            let a = abs(FrontGearAngles.angle(of: "true Sun 56", at: moment) - first)
            #expect(min(a, 2 * .pi - a) < 1e-9)
        }
    }

    /// The true Sun's follower, worked out from where its pin is, keeps the same angle to the
    /// true Sun's pointer at every date: a wrong pin distance, side or apogee would make the
    /// pointer wander by up to twice the 2.39° correction.
    @Test func trueSunFollowerPointsWhereThePointerDoes() {
        let offsets = Self.moments.map { moment in
            FrontDials.degrees(FrontGearAngles.trueSunFollower(at: moment) - FrontDials(at: moment).sunPointer)
        }
        let spread = offsets.map { min(abs($0 - offsets[0]), 360 - abs($0 - offsets[0])) }.max()!
        #expect(spread < 1e-6, "the true Sun's pointer wanders \(spread)° from its follower")
    }

    /// Each superior planet's pin gear turns at its period relation relative to the plate: σ / Y
    /// forwards [F2021-SI §4.3.3], the synodic angle running back as fast (`Planet`); the slot and
    /// output gears' mean turns are the pin gear's and the reverse.
    @Test func superiorPinGearsTurnAtThePeriodRelations() {
        for planet in FrontGearing.superiorPlanets {
            let t = FrontGearing.superiorTrain(planet), train = Planet.Train.of(planet)
            #expect(FrontGearing.gear(t.pinGear).turnsOnB1 == Fraction(Int128(train.synodicCycles), Int128(train.years)), "\(planet)")
            #expect(FrontGearing.gear(t.pinGear).turnsOnB1 == -train.signedSynodicTurnsPerYear)
            #expect(FrontGearing.gear(t.output).turnsOnB1 == -FrontGearing.gear(t.pinGear).turnsOnB1)
        }
    }

    /// Each superior planet's output gear, turned by the slot gear its pin drives, keeps the same
    /// angle to the planet's ring at every date, with either calibration, faithful or re-anchored:
    /// a wrong pin direction, offset or mirror would make the ring wander by tens of degrees.
    @Test func superiorOutputPointsWhereTheRingDoes() {
        for planet in FrontGearing.superiorPlanets {
            for options in Self.settings {
                let output = FrontGearing.superiorTrain(planet).output
                let offsets = Self.moments.map { moment in
                    FrontDials.degrees(FrontGearAngles.angle(of: output, at: moment, options: options) * 180 / .pi
                                       - FrontDials(at: moment, options: options).planets[planet]!)
                }
                let spread = offsets.map { min(abs($0 - offsets[0]), 360 - abs($0 - offsets[0])) }.max()!
                #expect(spread < 1e-6, "\(planet) \(Self.name(options)): the ring wanders \(spread)° from its output gear")
            }
        }
    }
}
