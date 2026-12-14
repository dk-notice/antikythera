#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// A planet at a moment, as the 2021 model's gearing shows it on its ring. Hypothetical: no
/// planet gear survives, except perhaps Venus's 63 in Fragment D [F2021-SI §5].
///
/// Every planet's mechanism comes down to the same picture [F2021-SI §4.2.2, §4.3.3]: two
/// vectors added, one turning with b1 at the mean Sun's rate (from the Earth to the Sun), one
/// turning at the planet's own rate round the Sun (from the Sun to the planet), their lengths in
/// the ratio of the planet's distance from the Sun. Mercury and Venus do it directly: a pin on
/// the last gear of a train on b1 is tracked by a slotted follower pivoted on the central axis,
/// and the follower turns the ring. Mars, Jupiter and Saturn do it indirectly on the Circular
/// Plate, by a pin-and-slot between two gears on axes a small "offset" apart, whose variable
/// output an equal gear turns the right way; F2021-SI proves it gives the same sum. So the ring
/// points along the Sun's direction plus the planet's distance times the planet's direction
/// round the Sun: the ancient deferent and epicycle, without eccentricity.
///
/// What the gearing fixes is the synodic angle, the planet's place round the Sun less the
/// Earth's, which grows by the train's period relation: Σ synodic cycles in Y of b1's turns
/// (Mercury 1513 in 480). Everything is set once at the epoch (`Calibration`).
public struct Planet: Sendable, Equatable {
    public enum Name: String, CaseIterable, Sendable {
        case mercury, venus, mars, jupiter, saturn

        /// How its parts are named, as the papers write it: "Mercury 72", "Mars pin".
        public var title: String { rawValue.prefix(1).uppercased() + rawValue.dropFirst() }
    }

    public let name: Name
    /// The synodic angle: the planet's longitude round the Sun less the Earth's, degrees,
    /// 0 ..< 360; 180 at conjunction with the Sun (beyond it for Mercury and Venus), 0 at
    /// opposition (Mars, Jupiter, Saturn) or inferior conjunction (Mercury, Venus).
    public let synodicAngle: Double
    /// The planet's ecliptic longitude where its ring's marker stands, degrees, 0 ..< 360.
    public let longitude: Double

    public init(_ name: Name, at moment: Moment, options: ReconstructionOptions = .standard) {
        let train = Train.of(name)
        let calibration = Calibration(name, options)
        self.name = name
        synodicAngle = Self.synodicAngle(train, calibratedTo: calibration.synodicAngle, at: moment)
        longitude = Moon.degrees(train.direction(meanSun: Self.gearedMeanSun(at: moment), synodicAngle: synodicAngle)
                                 + calibration.pointerOffset)
    }

    /// The synodic angle at `moment` of a pin gear set to `epochAngle` at the epoch.
    static func synodicAngle(_ train: Train, calibratedTo epochAngle: Double, at moment: Moment) -> Double {
        let turns = train.signedSynodicTurnsPerYear * MainDrive.turns(at: moment)
        return Moon.degrees(epochAngle + turns.fractionalPart.doubleValue * 360)
    }

    /// The mean Sun as b1 carries it, which the planets' trains ride on: as `BackDials` reads it
    /// faithfully, without computing every back dial. Re-anchoring sets the Date pointer, not
    /// b1, so the trains keep this one.
    static func gearedMeanSun(at moment: Moment) -> Double {
        (Epoch.meanSunLongitude + BackGearing.b.turns(at: moment) * Fraction(360)).modulo(Fraction(360)).doubleValue
    }

    // MARK: The gear trains

    /// One planet's train [F2021-SI Figs. S21, S23; F2021 Fig. 3]: a fixed gear g1 at the center,
    /// g2 + g3 on one arbor, an idler g4, the pin gear g5; on the Circular Plate, then a slot
    /// gear and an equal output gear. The pin geometry is [F2021-SI Table S9].
    public struct Train: Sendable, Equatable {
        public let name: Name
        /// g1 to g5: fixed gear, g2, g3, idler, pin gear.
        public let teeth: [Int]
        /// The slot gear and the output gear, equal (Mars, Jupiter, Saturn); empty for Mercury and Venus.
        public let outputTeeth: [Int]
        /// Mercury and Venus, whose trains ride on b1 with a follower; the others ride on the
        /// Circular Plate with a pin-and-slot.
        public let isInferior: Bool
        /// The period relation the train is built on: `synodicCycles` in `years`.
        public let synodicCycles: Int
        public let years: Int
        /// The pin's distance from the pin gear's center, mm; and for Mercury and Venus the
        /// distance from the central axis to the pin gear's (i), for the others the offset between
        /// the pin gear's and the slot gear's axes (o) [F2021-SI Table S9].
        public let pinDistance: Double
        public let baseDistance: Double

        /// The pin gear's turns relative to the table it rides on (b1 or the Circular Plate) for
        /// one turn of the table, from the teeth alone: g1·g3 / (g2·g5), the idler only reversing
        /// [F2021-SI §4.2.2, §4.3.3]. It is the synodic cycles a year: the table turns once a
        /// year with the mean Sun, so the pin turns round the Sun relative to the Sun's direction.
        public var synodicTurnsPerYear: Fraction {
            let t = teeth.map { Int128($0) }
            return Fraction(t[0] * t[2], t[1] * t[4])
        }

        /// The planet's distance from the Sun in the Earth's, as the pin geometry builds it in:
        /// d / i for Mercury and Venus, d / o for the others [F2021-SI Table S9].
        public var distance: Double { pinDistance / baseDistance }

        /// The ring's direction for a given mean Sun and synodic angle, degrees: the Earth–Sun
        /// vector, one unit along the mean Sun, plus the Sun–planet vector, `distance` units along
        /// the planet's longitude round the Sun, which is the Earth's (the mean Sun's, plus 180°)
        /// plus the synodic angle.
        func direction(meanSun: Double, synodicAngle: Double) -> Double {
            let sun = meanSun * .pi / 180, aroundSun = (meanSun + 180 + synodicAngle) * .pi / 180
            let x = cos(sun) + distance * cos(aroundSun), y = sin(sun) + distance * sin(aroundSun)
            return atan2(y, x) * 180 / .pi
        }

        public static let all: [Train] = [
            Train(name: .mercury, teeth: [51, 72, 89, 40, 20], outputTeeth: [], isInferior: true,       // [F2021-SI Fig. S21]
                  synodicCycles: 1513, years: 480, pinDistance: 14.04, baseDistance: 36.0),           // [F2021 Fig. 2; F2021-SI Table S9]
            Train(name: .venus, teeth: [51, 44, 34, 26, 63], outputTeeth: [], isInferior: true,         // [F2021-SI Fig. S21]
                  synodicCycles: 289, years: 462, pinDistance: 20.01, baseDistance: 27.8),            // [F2021 Fig. 2; F2021-SI Table S9]
            Train(name: .mars, teeth: [56, 64, 38, 40, 71], outputTeeth: [80, 80], isInferior: false,   // [F2021-SI Fig. S23]
                  synodicCycles: 133, years: 284, pinDistance: 10.00, baseDistance: 6.58),            // [F2021 Fig. 2; F2021-SI Table S9]
            Train(name: .jupiter, teeth: [56, 64, 45, 40, 43], outputTeeth: [65, 65], isInferior: false, // [F2021-SI Fig. S23]
                  synodicCycles: 315, years: 344, pinDistance: 8.22, baseDistance: 1.58),             // [F2021 Fig. 2; F2021-SI Table S9]
            Train(name: .saturn, teeth: [56, 52, 61, 40, 68], outputTeeth: [86, 86], isInferior: false, // [F2021-SI Fig. S23]
                  synodicCycles: 427, years: 442, pinDistance: 14.37, baseDistance: 1.50),            // [F2021 Fig. 2; F2021-SI Table S9]
        ]

        public static func of(_ name: Name) -> Train { all.first { $0.name == name }! }

        /// The synodic angle's turns a year, signed: forwards for Mercury and Venus, which
        /// overtake the Earth; backwards for the others, which the Earth overtakes.
        public var signedSynodicTurnsPerYear: Fraction {
            isInferior ? synodicTurnsPerYear : -synodicTurnsPerYear
        }
    }

    // MARK: Calibration

    /// How the planets were set at the epoch, by the procedure FJ2012 §3.9 describes: the pin gear
    /// set to the planet's synodic phase on the calibration date, then the ring's marker set
    /// on its tube to the planet's observed longitude. The date is the epoch, FM1, so all the
    /// outputs share one start (owner, 2026-12-06). F2021 publishes no values; the planets'
    /// places at FM1 are JPL's [JPL], fetched by `scripts/fetch-planets.py`.
    ///
    /// Re-anchored, the same procedure is done again on the anchor date, to the planets' places
    /// then (`Reanchor.Sky.planets`): the pin gear moved on by whole teeth from where the epoch's
    /// setting has turned it to (or exactly), and the marker set again on its tube.
    public struct Calibration: Sendable, Equatable {
        /// A planet's place in the sky on a calibration date, degrees: its synodic angle (from
        /// heliocentric longitudes, the planet's less the Earth's) and its geocentric longitude.
        public struct Place: Sendable, Equatable {
            public let synodicAngle: Double
            public let longitude: Double

            public init(synodicAngle: Double, longitude: Double) {
                self.synodicAngle = synodicAngle
                self.longitude = longitude
            }
        }

        /// The synodic angle the pin gear stands at at the epoch, degrees: set then, or, when
        /// re-anchored, as the setting on the anchor date carries back to it through the train.
        public let synodicAngle: Double
        /// How far the marker is turned on its tube from where the gearing alone would point it,
        /// degrees, so the ring reads the observed longitude on the calibration date.
        public let pointerOffset: Double

        public init(_ name: Name, _ options: ReconstructionOptions) {
            let train = Train.of(name)
            let sky = Self.skyAtEpoch[name]!
            let atEpoch: Double = switch options.planetCalibration {
            case .exact: sky.synodicAngle
            case .wholeTooth: Self.nearestWholeTooth(sky.synodicAngle, pinGearTeeth: train.teeth[4])
            }
            guard let anchor = options.reanchor, let place = anchor.sky.planets[name] else {
                synodicAngle = atEpoch
                pointerOffset = Self.offset(train, place: sky, meanSun: Epoch.meanSunLongitude.doubleValue, synodicAngle: atEpoch)
                return
            }
            // Where the epoch's setting has turned the pin by the anchor date, and how far the
            // sky is from it: made up exactly, or by the nearest whole tooth.
            let running = Planet.synodicAngle(train, calibratedTo: atEpoch, at: anchor.moment)
            let wanted = Moon.degrees(place.synodicAngle - running + 180) - 180
            let step = 360 / Double(train.teeth[4])
            let made = switch options.planetCalibration {
            case .exact: wanted
            case .wholeTooth: (wanted / step).rounded() * step
            }
            synodicAngle = Moon.degrees(atEpoch + made)
            pointerOffset = Self.offset(train, place: place, meanSun: Planet.gearedMeanSun(at: anchor.moment),
                                        synodicAngle: Moon.degrees(running + made))
        }

        /// The calibration at the epoch with `setting`, faithful.
        public init(_ name: Name, _ setting: ReconstructionOptions.PlanetCalibration) {
            self.init(name, ReconstructionOptions(planetCalibration: setting))
        }

        /// The marker's turn on its tube that makes the ring read `place`'s longitude.
        static func offset(_ train: Train, place: Place, meanSun: Double, synodicAngle: Double) -> Double {
            Moon.degrees(place.longitude - train.direction(meanSun: meanSun, synodicAngle: synodicAngle) + 180) - 180
        }

        /// The pin gear can only be put back where its teeth mesh. In FJ2012's trains it meshes the
        /// fixed gear, so its steps are one of that gear's teeth (Mars: 360°/79) [FJ2012 §3.9]; in
        /// the 2021 trains it meshes an idler, so the step is taken as one of its own teeth
        /// (chosen, step 7a). The steps count from conjunction (synodic angle 180°), where the pin
        /// lies on the line from the center through the pin gear's axis: the 2021 model makes its
        /// outputs line up with b1's spokes for calibration [F2021-SI §6.2.5], taken here to mean
        /// the gears mesh there (chosen: not published, step 7a).
        static func nearestWholeTooth(_ angle: Double, pinGearTeeth: Int) -> Double {
            let step = 360 / Double(pinGearTeeth)
            return 180 + ((angle - 180) / step).rounded() * step
        }

        /// The planets at FM1, −204 May 12 13:21 UT: the synodic angle from JPL's heliocentric
        /// longitudes (the planet's less the Earth's) and the apparent geocentric longitude,
        /// ecliptic and equinox of date, degrees [JPL] (`Tests/MechanismTests/Data/jpl-planets-epoch.csv`).
        static let skyAtEpoch: [Name: Place] = [
            .mercury: Place(synodicAngle: 227.2785, longitude: 58.3444),  // [JPL]
            .venus: Place(synodicAngle: 304.8328, longitude: 91.7347),    // [JPL]
            .mars: Place(synodicAngle: 242.4191, longitude: 86.8890),     // [JPL]
            .jupiter: Place(synodicAngle: 224.0892, longitude: 84.7632),  // [JPL]
            .saturn: Place(synodicAngle: 225.7336, longitude: 88.8687),   // [JPL]
        ]
    }
}
