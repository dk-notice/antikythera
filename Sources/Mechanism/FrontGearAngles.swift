#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Where each part of the gearing on b1's front stands at a moment: every gear's angle, the
/// inferior planets' pins and the followers that track them, the true Sun's pin and follower, and
/// the superior planets' pins and slot gears. Built in steps 7c to 7e
/// (docs/features/front-gearing.md, docs/features/circular-plate.md).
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
        // A slot gear is turned by its pin, not by a mesh: it starts where the standard
        // calibration's pin puts its slot, so its output gear can be meshed to it.
        for planet in FrontGearing.superiorPlanets {
            angles[FrontGearing.superiorTrain(planet).slotGear] = slotAtEpoch(planet, options: .standard)
        }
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
    /// b1's plus its own on b1; the whole turns go before anything becomes a double. A superior
    /// planet's slot and output gears turn unevenly, from where its pin is (`options` sets the pin).
    public static func angle(of gear: String, at moment: Moment, options: ReconstructionOptions = .standard) -> Double {
        if let uneven = superiorUnevenAngle(of: gear, at: moment, options: options) { return uneven }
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
        let synodic = Planet.Calibration(planet, options).synodicAngle
        let wanted = (axisDirection + 180 + synodic) * .pi / 180
        return wanted - angle(of: gear, at: Epoch.moment)
    }

    /// The pin of an inferior planet at `moment`: on its disk, at the pin distance d from the pin
    /// gear's axis [F2021-SI Table S9], turning with the gear.
    public static func pin(_ planet: Planet.Name, at moment: Moment, options: ReconstructionOptions = .standard) -> PlanePoint {
        pin(on: FrontGearing.pinGear(planet)!, at: moment, pinOnGear: pinOnGear(planet, options: options),
            distance: Planet.Train.of(planet).pinDistance)
    }

    /// A pin `distance` from `gear`'s axis at `moment`, fixed on the gear `pinOnGear` radians
    /// clockwise from its tooth 0, so it turns with it.
    static func pin(on gear: String, at moment: Moment, pinOnGear: Double, distance: Double) -> PlanePoint {
        let degrees = (angle(of: gear, at: moment) + pinOnGear) * 180 / .pi
        return center(of: gear, at: moment).moved(distance, clockwiseFromTwelve: degrees)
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
        let axis = direction(of: center(of: "true Sun 56", at: Epoch.moment))
        let alongSpoke = axis - FrontDials(at: Epoch.moment).datePointer
        let apogee = FrontLayout.direction(ofLongitude: Sun.apogee).doubleValue
        return (apogee + alongSpoke) * .pi / 180 - angle(of: "true Sun 56", at: Epoch.moment)
    }()

    /// The true Sun's pin at `moment`: on the crank of the 56's arbor, the eccentricity's distance
    /// from the gear's axis (`CircularPlateLayout.trueSunPinDistance`).
    public static func trueSunPin(at moment: Moment) -> PlanePoint {
        pin(on: "true Sun 56", at: moment, pinOnGear: trueSunPinOnGear, distance: CircularPlateLayout.trueSunPinDistance)
    }

    /// The true Sun's follower at `moment`, degrees clockwise from 12, 0 ..< 360: it pivots on the
    /// center and points at the pin. Its tube turns the true Sun's ring and pointer.
    public static func trueSunFollower(at moment: Moment) -> Double {
        direction(of: trueSunPin(at: moment))
    }

    // MARK: The superior planets' pins and slots

    /// Which way a superior planet's pin points from its pin gear's axis on b1 unturned, degrees:
    /// the offset's direction (from the slot gear's axis to the pin gear's) less 180° and the
    /// synodic angle. The output gear is the slot gear
    /// mirrored (it turns back as far as the slot gear goes forward), so the output points along
    /// the plate's turn less the slot's direction from the slot gear's axis: the offset o turning
    /// with the plate, plus the pin distance d turning with the plate less the pin's direction.
    /// For that sum to be the ring's, the Sun plus d / o times the planet round the Sun (`Planet`),
    /// the pin's direction has to be this; at conjunction (180°) it points along the offset
    /// [F2021-SI §4.3.3].
    static func superiorPinDirection(_ planet: Planet.Name, synodicAngle: Double) -> Double {
        CircularPlateLayout.offsetDirection(planet) - 180 - synodicAngle
    }

    /// The slot gear's angle relative to b1 at the epoch, radians: its slot, cut along its tooth 0,
    /// points from its axis to the pin.
    static func slotAtEpoch(_ planet: Planet.Name, options: ReconstructionOptions) -> Double {
        let synodic = Planet.Calibration(planet, options).synodicAngle
        let pin = CircularPlateLayout.pinGearAxis(planet).moved(Planet.Train.of(planet).pinDistance,
                                                               clockwiseFromTwelve: superiorPinDirection(planet, synodicAngle: synodic))
        return slotDirection(from: CircularPlateLayout.slotAxis(planet), to: pin)
    }

    /// The direction from `axis` to `pin`, radians clockwise from 12.
    static func slotDirection(from axis: PlanePoint, to pin: PlanePoint) -> Double {
        atan2(pin.x - axis.x, pin.y - axis.y)
    }

    /// Where a superior planet's pin stands on its pin gear, radians clockwise from tooth 0, so it
    /// points the way `superiorPinDirection` says at the epoch. Calibrating re-meshes the pin gear,
    /// which the drawing doesn't show, as for Mercury and Venus.
    static func superiorPinOnGear(_ planet: Planet.Name, options: ReconstructionOptions) -> Double {
        let synodic = Planet.Calibration(planet, options).synodicAngle
        let wanted = (superiorPinDirection(planet, synodicAngle: synodic) + MainDrive.angle(at: Epoch.moment) * 180 / .pi) * .pi / 180
        return wanted - angle(of: FrontGearing.superiorTrain(planet).pinGear, at: Epoch.moment)
    }

    /// A superior planet's pin at `moment`: the pin distance d from its pin gear's axis [F2021-SI
    /// Table S9], turning with the gear.
    public static func superiorPin(_ planet: Planet.Name, at moment: Moment, options: ReconstructionOptions = .standard) -> PlanePoint {
        pin(on: FrontGearing.superiorTrain(planet).pinGear, at: moment, pinOnGear: superiorPinOnGear(planet, options: options),
            distance: Planet.Train.of(planet).pinDistance)
    }

    /// The slot gear's angle at `moment`: its slot points at the pin. The output gear has as many
    /// teeth, so it turns back, relative to the plate, as far as the slot gear has turned forward
    /// since the epoch. Nil for every other gear.
    static func superiorUnevenAngle(of gear: String, at moment: Moment, options: ReconstructionOptions) -> Double? {
        guard let planet = FrontGearing.unevenGears[gear] else { return nil }
        let t = FrontGearing.superiorTrain(planet)
        let slot = slotDirection(from: center(of: t.slotGear, at: moment), to: superiorPin(planet, at: moment, options: options))
        let b1 = b1Turns(at: moment).fractionalPart.doubleValue * 2 * .pi
        let radians = gear == t.slotGear ? slot : b1 + startingAngles[t.output]! - (slot - b1 - startingAngles[t.slotGear]!)
        return BackGearAngles.wrapped(radians / (2 * .pi)) * 2 * .pi
    }

    /// A point's direction from the center, degrees clockwise from 12, 0 ..< 360.
    public static func direction(of p: PlanePoint) -> Double {
        let d = atan2(p.x, p.y) * 180 / .pi
        return d < 0 ? d + 360 : d
    }
}
