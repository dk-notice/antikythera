#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Where each gear behind b1 that turns about a fixed axis stands at a moment: its arbor's exact
/// turns (`BackGearing`) plus the angle the gear was fixed to its arbor at.
///
/// When the machine was put together, each gear could be fixed to its arbor at any angle, and
/// each mesh engaged at any tooth. So each gear's starting angle is chosen here so its teeth sit
/// in the gaps of the gear driving it; the pointers' starting readings (`Epoch`, `BackDials`) are
/// a separate choice and are untouched. The ratios are exact, so teeth that mesh at the epoch
/// mesh at every moment (step 4a).
///
/// The gears of the Moon's uneven train (k1, k2, e6, e1, b3) are `LunarTable`'s; `angle(of:at:)`
/// hands them on to it.
public enum BackGearAngles {
    /// The arbor each gear is fixed to, by label, from `BackGearing`'s arbors.
    static let arbors: [String: Arbor] = Dictionary(uniqueKeysWithValues: BackGearing.all.flatMap { arbor in
        arbor.labels.map { ($0, arbor) }
    })

    /// Every gear drawn turning about a fixed axis, b1 first, in `GearSpec.back`'s order.
    public static let gears: [String] = GearSpec.back.map(\.label).filter { arbors[$0] != nil }

    /// Each gear's angle on its arbor at the epoch, radians clockwise seen from the front, from
    /// tooth 0's tip at 12 o'clock. b1's is its turn from Fragment A's position
    /// (`MainDrive.turnsAtEpoch`); a gear no other gear drives is fixed at 0; a driven gear is
    /// turned so a gap of its own faces the tooth of its driver on the line between their axes.
    public static let startingAngles: [String: Double] = {
        var angles = Dictionary(uniqueKeysWithValues: gears.map { ($0, 0.0) })
        angles["b1"] = MainDrive.turnsAtEpoch.doubleValue * 2 * .pi
        for (driver, driven) in BackLayout.meshes where arbors[driver] != nil && arbors[driven] != nil {
            angles[driven] = meshingAngle(driven: driven, driver: driver, driverAngle: angles[driver]!,
                                          from: BackLayout.center(of: driver), to: BackLayout.center(of: driven))
        }
        return angles
    }()

    /// The angle that sets a gap of `driven` against `driver`'s teeth at the epoch, with their
    /// axes at `from` and `to` then (the k gears' axes move with the e3/e4 table).
    ///
    /// A point at angle ψ + ε on the driver's pitch circle (ψ the direction of the line from the
    /// driver's axis to the driven's, ε clockwise) lies at r·ε along the line's clockwise tangent;
    /// on the driven gear, whose contact point lies at ψ + π, the clockwise tangent points the
    /// other way. So a driver's tip a fraction f of a tooth clockwise past the line meets the
    /// driven gear's teeth a fraction f of a tooth counterclockwise of its contact point (counting in
    /// teeth, since both gears pass the same number of teeth through the mesh). The driven gear's
    /// gap there is half a tooth past a tip.
    static func meshingAngle(driven: String, driver: String, driverAngle: Double,
                             from: PlanePoint, to: PlanePoint) -> Double {
        guard let a = GearSpec.back(driver), let b = GearSpec.back(driven) else {
            preconditionFailure("BackGearAngles: no gear spec for \(driver) or \(driven)")
        }
        return meshingAngle(drivenTeeth: b.teeth, driverTeeth: a.teeth, driverAngle: driverAngle, from: from, to: to)
    }

    /// The same, for gears given by their tooth counts (the front gearing, `FrontGearAngles`).
    static func meshingAngle(drivenTeeth: Int, driverTeeth: Int, driverAngle: Double,
                             from: PlanePoint, to: PlanePoint) -> Double {
        let line = atan2(to.x - from.x, to.y - from.y)  // clockwise from 12 seen from the front
        let toothA = 2 * Double.pi / Double(driverTeeth), toothB = 2 * Double.pi / Double(drivenTeeth)
        let f = wrapped((driverAngle - line) / toothA)   // driver's nearest tip past the line, in teeth
        return wrapped((line + .pi) / (2 * .pi) + (-f - 0.5) * toothB / (2 * .pi)) * 2 * .pi
    }

    /// A number of turns or teeth brought into 0 ..< 1.
    static func wrapped(_ x: Double) -> Double {
        let r = x - x.rounded(.down)
        return r < 1 ? r : 0
    }

    /// A gear's angle at `moment`: radians clockwise seen from the front, in 0 ..< 2π. The arbor's
    /// whole turns are taken off exactly before anything becomes a double. `options` matters only
    /// to the Moon's uneven train, re-meshed when re-anchored (`LunarTable`).
    public static func angle(of gear: String, at moment: Moment, options: ReconstructionOptions = .standard) -> Double {
        if gear == "b1" { return MainDrive.angle(at: moment) }
        if LunarTable.gears.contains(gear) { return LunarTable.angle(of: gear, at: moment, options: options) }
        guard let arbor = arbors[gear], let start = startingAngles[gear] else {
            preconditionFailure("BackGearAngles: \(gear) doesn't turn about a fixed axis")
        }
        return wrapped(arbor.turns(at: moment).fractionalPart.doubleValue + start / (2 * .pi)) * 2 * .pi
    }
}
