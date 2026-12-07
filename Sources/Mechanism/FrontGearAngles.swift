import Foundation

/// Where each part of the gearing on b1's front stands at a moment: every gear's angle, the
/// inferior planets' pins and the followers that track them. Built in step 7c
/// (docs/features/front-gearing.md).
///
/// A gear on b1 turns with b1 plus its own turns relative to b1 (`FrontGearing`), both exact
/// fractions of b1's turns since the epoch, so nothing drifts. As behind b1 (`BackGearAngles`),
/// each driven gear is set at the epoch so a gap of its own faces its driver's tooth; a fixed gear
/// stands where b1's frame puts it at the epoch.
public enum FrontGearAngles {
    /// Each gear's angle relative to b1 at the epoch, radians clockwise seen from the front.
    static let startingAngles: [String: Double] = {
        var angles = Dictionary(uniqueKeysWithValues: FrontGearing.gears.map { ($0.spec.label, 0.0) })
        // A fixed gear stands still while b1 has turned to its place at the epoch, so relative to
        // b1 it stands that far back.
        for label in FrontGearing.fixedGears { angles[label] = -MainDrive.turnsAtEpoch.doubleValue * 2 * .pi }
        for (driver, driven) in FrontGearing.meshes {
            angles[driven] = BackGearAngles.meshingAngle(drivenTeeth: FrontGearing.gear(driven).spec.teeth,
                                                         driverTeeth: FrontGearing.gear(driver).spec.teeth,
                                                         driverAngle: angles[driver]!,
                                                         from: FrontGearLayout.center(of: driver),
                                                         to: FrontGearLayout.center(of: driven))
        }
        return angles
    }()

    /// b1's turns at `moment` since Fragment A's position: its angle's turns, exactly.
    static func b1Turns(at moment: Moment) -> Fraction { MainDrive.turnsAtEpoch + MainDrive.turns(at: moment) }

    /// A gear's angle at `moment`: radians clockwise seen from the front, 0 ..< 2π. Its turns are
    /// b1's plus its own on b1; the whole turns go before anything becomes a double.
    public static func angle(of gear: String, at moment: Moment) -> Double {
        let g = FrontGearing.gear(gear)
        let turns = b1Turns(at: moment) + g.turnsOnB1 * MainDrive.turns(at: moment)
        return BackGearAngles.wrapped(turns.fractionalPart.doubleValue + startingAngles[gear]! / (2 * .pi)) * 2 * .pi
    }

    /// A gear's axis at `moment`: its place on b1, carried round by b1.
    public static func center(of gear: String, at moment: Moment) -> PlanePoint {
        FrontGearLayout.center(of: gear).turned(MainDrive.angle(at: moment) * 180 / .pi)
    }

    // MARK: Pins and followers

    /// Where an inferior planet's pin stands on its pin gear, radians clockwise from the gear's
    /// tooth 0, so that at the epoch it points away from the pin gear's axis by 180° plus the
    /// calibrated synodic angle (`Planet.Calibration`): at 0, inferior conjunction, it points back
    /// towards the center. The pin is on a disk riveted to the gear; calibrating it re-meshes the
    /// gear, which the drawing doesn't show.
    static func pinOnGear(_ planet: Planet.Name, options: ReconstructionOptions) -> Double {
        let gear = FrontGearing.pinGear(planet)!
        let axisDirection = direction(of: center(of: gear, at: Epoch.moment))
        let synodic = Planet.Calibration(planet, options.planetCalibration).synodicAngle
        let wanted = (axisDirection + 180 + synodic) * .pi / 180
        return wanted - angle(of: gear, at: Epoch.moment)
    }

    /// The pin of an inferior planet at `moment`: on its disk, at the pin distance d from the pin
    /// gear's axis [F2021-SI Table S9], turning with the gear.
    public static func pin(_ planet: Planet.Name, at moment: Moment, options: ReconstructionOptions = .standard) -> PlanePoint {
        let gear = FrontGearing.pinGear(planet)!
        let degrees = (angle(of: gear, at: moment) + pinOnGear(planet, options: options)) * 180 / .pi
        return center(of: gear, at: moment).moved(Planet.Train.of(planet).pinDistance, clockwiseFromTwelve: degrees)
    }

    /// The follower's direction at `moment`, degrees clockwise from 12, 0 ..< 360: it pivots on
    /// the center and its slot holds the pin, so it points at the pin. Its tube turns the
    /// planet's ring, so the ring's marker stands at this direction plus a fixed angle
    /// (`FrontGearingTests`).
    public static func follower(_ planet: Planet.Name, at moment: Moment, options: ReconstructionOptions = .standard) -> Double {
        direction(of: pin(planet, at: moment, options: options))
    }

    // MARK: The true Sun's pin and follower

    /// Where the true Sun's pin stands on its 56, radians clockwise from the gear's tooth 0. The 56
    /// keeps one direction in space all year (`Sun.pinGearTurnsPerYear`), so the pin always points
    /// the same way from the gear's axis: towards the apogee, turned as far as the gear's axis
    /// stands from the Date pointer on b1. The gear's axis goes round with the mean Sun, so the pin
    /// is the Sun on Hipparchos' eccentre, turned that same fixed angle, and so is the follower
    /// that points at it (`Sun`; `FrontGearingTests`).
    static let trueSunPinOnGear: Double = {
        let axis = direction(of: center(of: "true sun 56", at: Epoch.moment))
        let alongSpoke = axis - FrontDials(at: Epoch.moment).datePointer
        let apogee = FrontLayout.direction(ofLongitude: Sun.apogee).doubleValue
        return (apogee + alongSpoke) * .pi / 180 - angle(of: "true sun 56", at: Epoch.moment)
    }()

    /// The true Sun's pin at `moment`: on the crank of the 56's arbor, the eccentricity's distance
    /// from the gear's axis (`CircularPlateLayout.trueSunPinDistance`).
    public static func trueSunPin(at moment: Moment) -> PlanePoint {
        let degrees = (angle(of: "true sun 56", at: moment) + trueSunPinOnGear) * 180 / .pi
        return center(of: "true sun 56", at: moment).moved(CircularPlateLayout.trueSunPinDistance, clockwiseFromTwelve: degrees)
    }

    /// The true Sun's follower at `moment`, degrees clockwise from 12, 0 ..< 360: it pivots on the
    /// center and points at the pin. Its tube turns the true Sun's ring and pointer.
    public static func trueSunFollower(at moment: Moment) -> Double {
        direction(of: trueSunPin(at: moment))
    }

    /// A point's direction from the center, degrees clockwise from 12, 0 ..< 360.
    public static func direction(of p: PlanePoint) -> Double {
        let d = atan2(p.x, p.y) * 180 / .pi
        return d < 0 ? d + 360 : d
    }
}
