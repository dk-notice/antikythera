import Foundation
import Testing
@testable import Mechanism

/// The mean and true Sun (`Sun`): the 2021 three-gear train on the Circular Plate and Hipparchos'
/// eccentre in its pin.
@Suite struct SunTests {
    let degree = Double.pi / 180

    /// Equal end gears with an idler between them: the pin gear keeps its orientation as the plate
    /// carries it round, so the anomaly's period is the year, the period relation (1, 1)
    /// [F2021-SI Fig. S23].
    @Test func pinGearKeepsItsDirection() {
        #expect(Sun.pinGearTurnsPerYear == Fraction(0))
    }

    /// At apogee and perigee the follower adds nothing; past apogee the true Sun is behind the mean
    /// (slow), past perigee ahead. Its largest swing is arcsin(1/24) both ways, within 0.01° of
    /// Hipparchos' largest equation, 2;23° [Almagest III.4].
    @Test func followerSwingsAbout2Point4Degrees() {
        func correction(atMeanLongitude degrees: Double) -> Double {
            PinAndSlot.correction(anomaly: (degrees - Sun.apogee.doubleValue) * degree, eccentricity: Sun.eccentricity.doubleValue)
        }
        #expect(abs(correction(atMeanLongitude: 65.5)) < 1e-12)
        #expect(abs(correction(atMeanLongitude: 245.5)) < 1e-12)
        #expect(correction(atMeanLongitude: 100) < 0 && correction(atMeanLongitude: 280) > 0)
        let samples = (0..<3600).map { correction(atMeanLongitude: Double($0) / 10) }
        #expect(abs(samples.max()! - Sun.largestCorrection) < 1e-5)
        #expect(abs(samples.min()! + Sun.largestCorrection) < 1e-5)
        #expect(abs(Sun.largestCorrection / degree - (2 + 23.0 / 60)) < 0.01)
    }

    /// At FM1 the mean Sun is at 46.53° and the Sun is 18.97° short of its apogee, so the true Sun
    /// is ahead of the mean by arctan of the eccentre's geometry, about 0.78°.
    @Test func atFM1TheTrueSunIsAheadOfTheMean() {
        let sun = Sun(at: Epoch.moment)
        #expect(sun.meanLongitude == Fraction(4653, 100))
        let m = (46.53 - 65.5) * degree
        let expected = (atan2(sin(m), cos(m) + 1.0 / 24) - m) / degree
        #expect(abs(sun.anomalyCorrection - expected) < 1e-9)
        #expect(sun.anomalyCorrection > 0.7 && sun.anomalyCorrection < 0.85)
        #expect(abs(sun.longitude - (46.53 + expected)) < 1e-9)
    }

    /// The true Sun and the Date pointer agree twice a year, when the mean Sun passes the apogee
    /// and the perigee; the true Sun is never farther from the mean than the follower's swing.
    @Test func trueSunStaysNearTheDatePointer() {
        for days in stride(from: 0, to: 1461, by: 7) {
            let sun = Sun(at: Epoch.moment.adding(days: Fraction(days)))
            var apart = abs(sun.longitude - sun.meanLongitude.doubleValue)
            apart = min(apart, 360 - apart)
            #expect(apart <= Sun.largestCorrection / degree + 1e-9)
        }
    }
}
