#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Carman & Di Cocco's Moon phase device as drawn (step 43, docs/features/moon.md): the gears
/// that turn the phase sphere when `ReconstructionOptions.MoonPhase.carmanDiCocco` is set.
///
/// The paper's Fig. 31 has four gears [CDC2016 §3], Freeth's earlier arrangement with a pin
/// and slot added. u, on the Sun's axis, turns x beside it, as
/// many teeth. x carries a pin that runs in a slot on y, which lies over x on an axis a little
/// off x's, so y turns unevenly. y meshes the contrate z, as many teeth, from the side of the
/// sphere: z is q1, with its teeth facing away from the center as it was found in Fragment C,
/// which the paper argues was intended [CDC2016 §2]. x and y turn on a stepped stud fixed to
/// the cylinder, held by a bridge on the cheeks [CDC2016 Fig. 29].
///
/// The paper gives the arrangement and no tooth count or size for u, x and y, so every number
/// here is chosen: not published (step 43). All three gears, the pin, the stud and the bridge
/// are hypothetical. Places are in the cylinder's own frame: the Moon pointer along +y, x to
/// its right seen from the front; depths are below the sphere's arbor, towards the dial.
public enum MoonPhaseAnomaly {
    // MARK: Names

    public static let inputGear = "Moon phase input gear"
    public static let pinGear = "Moon phase pin gear"
    public static let slotGear = "Moon phase slot gear"
    public static let pin = "Moon phase pin"
    public static let stud = "Moon phase gear stud"
    public static let bridge = "Moon phase gear bridge"

    // MARK: Sizes and places

    /// The three gears are thinner than the 1.3 mm of the other lost gears: the slot gear's
    /// layer lies level with q1's teeth, and the layer below it must pass between q1's edge and
    /// the rim's edge when the sphere's arbor is behind the disc, 1.0 mm of room (the rim's
    /// 6.3 mm [W2006 p.326] less q1's 5.3 mm radius).
    public static let thickness = 0.8  // chosen: not published (step 43)
    /// The gap between the slot gear's layer and the layer below it, which q1's edge reaches into.
    public static let layerGap = 0.2   // chosen (step 43)

    /// q1's middle along the pointer: turned round in the same hole in the disc
    /// (`FrontDialLayout.q1Opening`), its back a clearance from the hole's inner end and its
    /// teeth towards the sphere.
    public static var q1Out: Double {
        FrontDialLayout.q1Opening.along.lowerBound + FrontDialLayout.phaseClearance + FrontGearing.q1.thickness / 2
    }
    /// How far the sphere's arbor stands out of q1's back, towards the center: "just a small
    /// part of the arbor ... projects about 0.8 mm beyond the contrate gear" [CDC2016 §1], times
    /// the 0.9 of their note 8, as the cylinder's sizes are (`FrontDialLayout.phaseArborTip`;
    /// until step 50, 0.8 as printed).
    public static var arborTip: Double { FrontDialLayout.phaseArborTip }
    /// The slot gear's axis along the pointer: as far beyond q1 as b0's axis is before it in the
    /// 2021 arrangement (`FrontDialLayout.q1Out`), so the same teeth mesh the same way, mirrored.
    public static var axisOut: Double { q1Out + FrontDialLayout.q1Out }

    /// y: 20 teeth of q1's size, to mesh q1 one to one [CDC2016 §3: "the same number of teeth"].
    public static let slotGearSpec = gear(slotGear, teeth: 20, pitch: FrontGearing.q1.pitchRadius)
    /// u and x: as many teeth as each other [CDC2016 §3], and each half the way from the center
    /// to the stud in radius, so x turns on the stud under y. With 20 teeth their module is
    /// 0.52, r1's [F2021-SI Table S8].
    public static let inputGearSpec = gear(inputGear, teeth: 20, pitch: axisOut / 2)
    public static let pinGearSpec = gear(pinGear, teeth: 20, pitch: axisOut / 2)

    private static func gear(_ label: String, teeth: Int, pitch: Double) -> GearSpec {
        let module = 2 * pitch / Double(teeth)
        return GearSpec(label: label, teeth: teeth, module: module, pitchRadius: pitch, tipRadius: pitch + module,
                        rootRadius: pitch - module, thickness: thickness, isLost: true)  // chosen: not published (step 43)
    }

    public static func spec(of label: String) -> GearSpec? {
        [inputGearSpec, pinGearSpec, slotGearSpec].first { $0.label == label }
    }

    /// The slot gear's middle below the sphere's arbor: where b0's is
    /// (`FrontDialLayout.b0BelowAxle`), 0.5 mm in from q1's tips.
    public static var slotGearBelowAxle: Double { FrontDialLayout.b0BelowAxle }
    /// The input and pin gears' middle below the arbor: the next layer towards the dial, and
    /// at least 0.1 mm under q1's edge, so q1 turns over them. With the slot gear 0.5 mm in from
    /// q1's tips the two agree; the second guards a later change to either (step 50).
    public static var pinGearBelowAxle: Double {
        max(slotGearBelowAxle + thickness + layerGap, FrontGearing.q1.tipRadius + 0.1 + thickness / 2)  // chosen (step 43)
    }

    /// The pin's distance from the pin gear's axis. It stands for the Earth–Sun distance, and
    /// the distance between the two gears' axes for the Earth–Moon distance [CDC2016 §3].
    public static let pinDistance = 2.4  // chosen: not published (step 43)
    public static let pinRadius = 0.3    // chosen (step 43)
    /// How far the pin gear's axis stands from the slot gear's, to the left of the pointer seen
    /// from the front: the pin's distance over the Sun's distance in Moon distances. 0.13 mm
    /// with Aristarchus's 19, 0.27 mm with Eudoxus's 9.
    public static func axisOffset(sunDistanceInMoonDistances ratio: Fraction) -> Double {
        pinDistance / ratio.doubleValue
    }
    /// The slot in the slot gear, out from its axis along its tooth 0: long enough for the
    /// nearest Sun the setting takes (`ReconstructionOptions.sunDistanceRange`), with the pin's
    /// radius and a clearance at each end.
    public static var slot: ClosedRange<Double> {
        let reach = pinDistance / Double(ReconstructionOptions.sunDistanceRange.lowerBound) + pinRadius + slotClearance
        return (pinDistance - reach)...(pinDistance + reach)
    }
    public static let slotClearance = 0.05  // chosen (step 43)
    public static var slotWidth: Double { 2 * (pinRadius + slotClearance) }

    /// The stud the two gears turn on, and the hole in each gear for it.
    public static let studRadius = 0.5  // chosen (step 43)
    public static var bore: Double { studRadius + slotClearance }

    /// The bridge across the cheeks' inner ends that carries the stud when the sphere's arbor is
    /// behind the disc [CDC2016 Fig. 29]: along the pointer, across it, and how thick. With the
    /// rod on the front the drum has no cheeks, and the stud is planted in the disc's back.
    public static var bridgeAlong: ClosedRange<Double> {
        (axisOut - 1.0)...max(FrontDialLayout.moonCheeksAlong.lowerBound + 1.2, axisOut + 1.0)  // chosen (step 43)
    }
    public static var bridgeHalfWidth: Double { FrontDialLayout.moonCheekGap / 2 + FrontDialLayout.moonCheekThickness }
    public static let bridgeThickness = 0.6  // chosen (step 43)

    // MARK: Where the parts stand at a moment

    /// The device at a moment, in the cylinder's frame: angles in degrees clockwise from the
    /// Moon pointer, seen from the front.
    public struct Position: Sendable, Equatable {
        /// Each gear's tooth 0.
        public let inputGear: Double, pinGear: Double, slotGear: Double
        /// The pin gear's axis and the pin, millimeters right of the pointer (x) and along it (y).
        public let pinGearAxis: PlanePoint, pin: PlanePoint
        /// q1's turn about the sphere's arbor, counterclockwise seen from its teeth.
        public let q1Spin: Double
    }

    /// Nil with the 2021 differential, which has none of these parts.
    ///
    /// The input gear turns with b1 on the mean Sun's tube, as b0 does. Seen from the cylinder,
    /// which turns with the Moon, it turns backwards by the elongation, so the pin gear it meshes
    /// turns forwards by it. The pin is set on its gear so that at new moon it stands on the
    /// line of the two axes, beyond the slot gear's: the pin's axis is the Earth, the pin the
    /// Sun, the slot's axis the Moon, and the slot points from the Moon to the Sun
    /// [CDC2016 §3, Fig. 33]. So the slot's direction from that line is `Moon.phase`.
    public static func position(at moment: Moment, options: ReconstructionOptions) -> Position? {
        guard case .carmanDiCocco(let ratio) = options.moonPhase else { return nil }
        let pointer = FrontDials(at: moment, options: options).moonPointer
        let input = FrontGearAngles.angle(of: "b0", at: moment, options: options) * 180 / .pi - pointer
        let slotAxis = PlanePoint(x: 0, y: axisOut)
        let pinAxis = PlanePoint(x: -axisOffset(sunDistanceInMoonDistances: ratio), y: axisOut)
        // Where the pin gear stands with the input gear's tooth 0 along the pointer, a gap of its
        // own against the input's teeth; from there it turns back as far as the input turns on,
        // tooth for tooth (`meshingAngle` alone gives only the nearest tooth's setting).
        let meshed = BackGearAngles.meshingAngle(drivenTeeth: pinGearSpec.teeth, driverTeeth: inputGearSpec.teeth,
                                                 driverAngle: 0, from: .origin, to: pinAxis) * 180 / .pi
        let pinGear = meshed - input * Double(inputGearSpec.teeth) / Double(pinGearSpec.teeth)
        // The line from the pin gear's axis to the slot gear's points to the pointer's right, 90°.
        let pin = pinAxis.moved(pinDistance, clockwiseFromTwelve: 90 + Moon(at: moment, options: options).elongation)
        let slotGear = atan2(pin.x - slotAxis.x, pin.y - slotAxis.y) * 180 / .pi
        // q1's teeth stand in the slot gear's gaps as they do in b0's (`FrontDial.q1Spin`), seen
        // in a mirror: half a tooth on from the slot gear's turn.
        return Position(inputGear: input, pinGear: pinGear, slotGear: slotGear, pinGearAxis: pinAxis, pin: pin,
                        q1Spin: slotGear + 180 / Double(slotGearSpec.teeth))
    }

    /// Where the pin sits on its gear: degrees clockwise from the gear's tooth 0. The same at
    /// every moment, since the pin is fixed in the gear (`MoonPhaseAnomalyTests`).
    static func pinOnGear(_ position: Position) -> Double {
        let direction = atan2(position.pin.x - position.pinGearAxis.x, position.pin.y - position.pinGearAxis.y) * 180 / .pi
        return Moon.degrees(direction - position.pinGear)
    }
}
