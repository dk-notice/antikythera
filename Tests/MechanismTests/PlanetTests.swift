import Foundation
import Testing
@testable import Mechanism

/// The planets' trains and how they were set at the epoch (`Planet`).
@Suite struct PlanetTests {
    /// Each train's teeth give exactly the period relation it was built on [F2021 Fig. 2;
    /// F2021-SI §3]: Mercury 1513 synodic cycles in 480 years, Venus 289 in 462, Mars 133 in 284,
    /// Jupiter 315 in 344, Saturn 427 in 442.
    @Test func eachTrainGivesItsPeriodRelation() {
        let relations: [Planet.Name: (Int128, Int128)] = [
            .mercury: (1513, 480), .venus: (289, 462), .mars: (133, 284), .jupiter: (315, 344), .saturn: (427, 442),  // [F2021 Fig. 2]
        ]
        for train in Planet.Train.all {
            let (cycles, years) = relations[train.name]!
            #expect(train.synodicTurnsPerYear == Fraction(cycles, years), "\(train.name)")
            #expect(Fraction(Int128(train.synodicCycles), Int128(train.years)) == Fraction(cycles, years), "\(train.name)")
        }
    }

    /// Mercury and Venus share the fixed 51, the Circular Plate's trains the fixed 56 [F2021-SI
    /// §6.2.8, Fig. S23]; on the plate the slot gear and the output gear are equal, so the output
    /// is only turned the right way round [F2021-SI §4.3.3].
    @Test func fixedGearsAreSharedAndOutputGearsEqual() {
        for train in Planet.Train.all {
            #expect(train.teeth[0] == (train.isInferior ? 51 : 56), "\(train.name)")
            #expect(train.outputTeeth.count == (train.isInferior ? 0 : 2), "\(train.name)")
            #expect(Set(train.outputTeeth).count <= 1, "\(train.name)")
        }
    }

    /// The pin geometry builds in each planet's distance from the Sun [F2021-SI Table S9]: Mercury
    /// 0.39, Venus 0.72, Mars 1.52, Jupiter 5.20, Saturn 9.58, in the Earth's.
    @Test func pinGeometryGivesThePlanetsDistances() {
        let distances: [Planet.Name: Double] = [.mercury: 0.39, .venus: 0.72, .mars: 1.52, .jupiter: 5.20, .saturn: 9.58]  // [F2021-SI Table S9]
        for train in Planet.Train.all {
            #expect(abs(train.distance - distances[train.name]!) < 0.005, "\(train.name): \(train.distance)")
        }
    }

    /// Calibrated by the published procedure [FJ2012 §3.9]: at the epoch every ring reads the
    /// planet's observed longitude, JPL's [JPL], with the pin gear set exactly or to a whole tooth.
    @Test(arguments: [ReconstructionOptions.PlanetCalibration.wholeTooth, .exact])
    func everyPlanetReadsTheSkyAtTheEpoch(_ calibration: ReconstructionOptions.PlanetCalibration) {
        let options = ReconstructionOptions(planetCalibration: calibration)
        for (name, sky) in Self.skyAtEpoch {
            let planet = Planet(name, at: Epoch.moment, options: options)
            #expect(abs(SkyTests.difference(planet.longitude, sky.longitude)) < 1e-6, "\(name)")
        }
    }

    /// Set exactly, the pin gear stands at the planet's synodic angle at the epoch [JPL]; set to
    /// a whole tooth, within half of one of its teeth of it, and a whole number of teeth from
    /// conjunction. Mercury's pin gear has 20 teeth, so its phase can be up to 9° off.
    @Test func wholeToothCalibrationIsWithinHalfAToothOfExact() {
        #expect(Self.skyAtEpoch.count == 5, "Data/jpl-planets-epoch.csv missing or unreadable: run scripts/fetch-planets.py")
        for (name, sky) in Self.skyAtEpoch {
            let exact = Planet(name, at: Epoch.moment, options: ReconstructionOptions(planetCalibration: .exact))
            let whole = Planet(name, at: Epoch.moment, options: ReconstructionOptions(planetCalibration: .wholeTooth))
            let step = 360 / Double(Planet.Train.of(name).teeth[4])
            #expect(abs(SkyTests.difference(exact.synodicAngle, sky.synodicAngle)) < 1e-6, "\(name)")
            #expect(abs(SkyTests.difference(whole.synodicAngle, exact.synodicAngle)) <= step / 2 + 1e-9, "\(name)")
            let teeth = SkyTests.difference(whole.synodicAngle, 180) / step
            #expect(abs(teeth - teeth.rounded()) < 1e-9, "\(name): \(teeth) teeth from conjunction")
        }
    }

    /// The setting changes what the rings show away from the epoch: a year on, the two settings'
    /// Mercury differs, since its phase was set up to 9° apart.
    @Test func calibrationSettingMovesTheRings() {
        let later = Epoch.moment.adding(days: Fraction(365))
        let exact = Planet(.mercury, at: later, options: ReconstructionOptions(planetCalibration: .exact))
        let whole = Planet(.mercury, at: later, options: ReconstructionOptions(planetCalibration: .wholeTooth))
        #expect(abs(SkyTests.difference(exact.longitude, whole.longitude)) > 0.1)
        #expect(FrontDials(at: later, options: ReconstructionOptions(planetCalibration: .exact)).planets
                != FrontDials(at: later).planets)
    }

    /// The deferent and epicycle with the planets' distances: Venus never strays more than
    /// arcsin 0.72 ≈ 46° from the mean Sun, Mercury arcsin 0.39 ≈ 23°; a superior planet at
    /// opposition (synodic angle 0) stands opposite the mean Sun and runs backwards. Checked
    /// every 5 days for 30 years.
    @Test func ringsMoveAsDeferentAndEpicycle() {
        var largest: [Planet.Name: Double] = [:]
        for day in stride(from: 0, to: 30 * 365, by: 5) {
            let moment = Epoch.moment.adding(days: Fraction(Int128(day)))
            let meanSun = BackDials(at: moment).meanSunLongitude.doubleValue
            for name in [Planet.Name.mercury, .venus] {
                // Less the marker's offset on its tube, to see the gearing alone.
                let gearing = Planet(name, at: moment).longitude - Planet.Calibration(name, .wholeTooth).pointerOffset
                let elongation = abs(SkyTests.difference(gearing, meanSun))
                largest[name] = max(largest[name] ?? 0, elongation)
            }
        }
        for name in [Planet.Name.mercury, .venus] {
            let greatest = asin(Planet.Train.of(name).distance) * 180 / .pi
            #expect(largest[name]! <= greatest + 1e-6, "\(name)")
            #expect(largest[name]! > greatest - 0.2, "\(name): reaches \(largest[name]!)°")
        }
        for name in [Planet.Name.mars, .jupiter, .saturn] {
            #expect(abs(SkyTests.difference(Planet.Train.of(name).direction(meanSun: 100, synodicAngle: 0), 280)) < 1e-9, "\(name)")
            let opposition = Self.firstMoment { Planet(name, at: $0).synodicAngle < 1 }
            let planet = Planet(name, at: opposition)
            let dayLater = Planet(name, at: opposition.adding(days: Fraction(1)))
            #expect(SkyTests.difference(dayLater.longitude, planet.longitude) < 0, "\(name) runs backwards at opposition")
        }
    }

    // MARK: Helpers

    static func firstMoment(_ condition: (Moment) -> Bool) -> Moment {
        for day in 0..<(3 * 365) {
            let moment = Epoch.moment.adding(days: Fraction(Int128(day)))
            if condition(moment) { return moment }
        }
        preconditionFailure("not found in three years")
    }

    /// `Data/jpl-planets-epoch.csv` [JPL], read here rather than taken from the code's constants.
    static let skyAtEpoch: [Planet.Name: (synodicAngle: Double, longitude: Double)] = {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Data/jpl-planets-epoch.csv")
        let text = (try? String(contentsOf: file, encoding: .utf8)) ?? ""
        return Dictionary(uniqueKeysWithValues: text.split(whereSeparator: \.isNewline).dropFirst().map { line in
            let f = line.split(separator: ",")
            return (Planet.Name(rawValue: String(f[0]))!, (Double(f[1])!, Double(f[2])!))
        })
    }()
}
