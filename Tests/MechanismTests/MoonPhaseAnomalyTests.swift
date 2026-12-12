import Foundation
import Testing
@testable import Mechanism

/// Carman & Di Cocco's phase gears as placed (step 43): the drawn pin-and-slot turns the sphere
/// by the phase the readout prints, the pin is fixed on its gear and stays in its slot, and the
/// gears fit inside the Moon phase cylinder in both arrangements.
@Suite struct MoonPhaseAnomalyTests {
    typealias A = MoonPhaseAnomaly
    typealias L = FrontDialLayout

    /// The nearest and farthest Sun the setting takes, and three ancient ratios between
    /// [CDC2016 §3].
    static let ratios = [2, 5, 9, 19, 1000].map { Fraction($0) }
    static func options(_ ratio: Fraction) -> ReconstructionOptions {
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ratio))
    }
    /// 90 moments 0.9 days apart from the epoch, nearly three synodic months, then 40 spread
    /// over 16 centuries.
    static let moments: [Moment] = (0..<90).map { Epoch.moment.adding(days: Fraction(Int128($0) * 9, 10)) }
        + (0..<40).map { CalendarDate("-499-01-01")!.moment.adding(days: Fraction(Int128($0) * 14_601_769, 1000)) }

    static func apart(_ a: Double, _ b: Double) -> Double { abs((a - b).remainder(dividingBy: 360)) }

    @Test func noneWithTheDifferential() {
        #expect(A.position(at: Epoch.moment, options: .standard) == nil)
    }

    /// The slot gear's turn from the line of the two axes, which lies across the pointer, is the
    /// phase `Moon` computes: the drawn pin and slot are the formula's.
    @Test(arguments: ratios)
    func slotGearTurnsByTheReadoutsPhase(_ ratio: Fraction) throws {
        let options = Self.options(ratio)
        for moment in Self.moments {
            let position = try #require(A.position(at: moment, options: options))
            let phase = Moon(at: moment, options: options).phase
            #expect(Self.apart(position.slotGear - 90, phase) < 1e-6, "slot \(position.slotGear - 90)°, phase \(phase)° at \(moment)")
        }
    }

    /// The pin gear's turn is set by the input gear's teeth and the pin's place by the
    /// elongation: the two agree, so the pin keeps one place on its gear at every moment.
    @Test(arguments: ratios)
    func pinIsFixedOnItsGear(_ ratio: Fraction) throws {
        let options = Self.options(ratio)
        let places = try Self.moments.map { A.pinOnGear(try #require(A.position(at: $0, options: options))) }
        for place in places {
            #expect(Self.apart(place, places[0]) < 1e-6, "the pin \(Self.apart(place, places[0]))° from where it started on its gear")
        }
    }

    /// The pin stays in the slot at every Sun distance the setting takes, and with the nearest
    /// Sun it uses the whole slot; the slot lies in the gear's metal, between its hole and its
    /// teeth; the pin gear stays in mesh with the input gear though its axis moves sideways.
    @Test(arguments: ratios)
    func pinStaysInItsSlot(_ ratio: Fraction) throws {
        let options = Self.options(ratio), slotAxis = PlanePoint(x: 0, y: A.axisOut)
        var reach: [Double] = []
        for moment in Self.moments {
            let position = try #require(A.position(at: moment, options: options))
            let d = position.pin.distance(to: slotAxis)
            #expect(d - A.pinRadius > A.slot.lowerBound && d + A.pinRadius < A.slot.upperBound, "the pin \(d) mm from the slot's axis")
            reach.append(d)
            // Two gears mesh at their pitch radii's sum; triangular teeth a module deep bear a
            // quarter of one more.
            let centers = position.pinGearAxis.distance(to: .origin)
            #expect(abs(centers - A.inputGearSpec.pitchRadius - A.pinGearSpec.pitchRadius) < A.pinGearSpec.module / 4, "\(centers) mm between centers")
        }
        let swing = A.pinDistance / ratio.doubleValue
        #expect(abs(reach.max()! - A.pinDistance - swing) < 0.02 * swing + 1e-9 && abs(A.pinDistance - reach.min()! - swing) < 0.02 * swing + 1e-9)
        #expect(A.slot.lowerBound - A.bore > 0.3 - 1e-9 && A.slotGearSpec.rootRadius - A.slot.upperBound > 0.3)
        #expect(A.pinDistance + A.pinRadius < A.pinGearSpec.rootRadius && A.pinDistance - A.pinRadius > A.bore)
    }

    /// The four gears in pairs of as many teeth [CDC2016 §3], so the sphere keeps the synodic
    /// month; the slot gear q1's size; the sizes within the surviving gears' modules
    /// [F2021-SI Table S8: 0.44 to 0.58].
    @Test func gearsComeInEqualPairs() {
        #expect(A.inputGearSpec.teeth == A.pinGearSpec.teeth && A.slotGearSpec.teeth == FrontGearing.q1.teeth)
        #expect(A.slotGearSpec.module == FrontGearing.q1.module)
        for spec in [A.inputGearSpec, A.pinGearSpec, A.slotGearSpec] {
            #expect(spec.module > 0.44 && spec.module < 0.58, "\(spec.label): module \(spec.module)")
            #expect(A.spec(of: spec.label) == spec)
            #expect(Evidence.gear(spec.label) == .hypothetical)
        }
    }

    /// The gears inside the cylinder (depths below the sphere's arbor): q1 turned round stays in
    /// its hole; the slot gear meets q1's band of teeth, a mirror of b0's place; the lower layer
    /// passes under q1's edge and, with the arbor behind the disc, above the rim's edge; with
    /// the rod on the front the slot gear is at least the front's gap under the disc; the bridge lies on
    /// the cheeks' inner ends, short of the piece between them, and over the slot gear; and all
    /// of it turns inside the spacer's opening, clear of the sphere.
    @Test func gearsFitInsideTheCylinder() {
        let q1 = FrontGearing.q1, opening = L.q1Opening, gap = 0.1
        #expect(A.q1Out - q1.thickness / 2 >= opening.along.lowerBound + L.phaseClearance - 1e-9)
        #expect(A.q1Out + q1.thickness / 2 + 2 * q1.module <= opening.along.upperBound - L.phaseClearance + 1e-9)
        #expect(abs((A.axisOut - A.q1Out) - L.q1Out) < 1e-9, "the slot gear as far from q1 as b0 is")
        // The arbor's tip stands out of q1's back, short of the central arbor's squared end
        // and the dome's post on it.
        let tip = A.q1Out - q1.thickness / 2 - A.arborTip
        #expect(A.arborTip > 0 && tip - max(L.moonCylinderSquareHole * 2.0.squareRoot() / 2, L.earthDomePostRadius) >= 1)
        #expect(A.slotGearBelowAxle == L.b0BelowAxle)
        let slotTop = A.slotGearBelowAxle - A.thickness / 2, lowerTop = A.pinGearBelowAxle - A.thickness / 2
        let lowerBottom = A.pinGearBelowAxle + A.thickness / 2
        #expect(lowerTop - q1.tipRadius >= gap - 1e-9, "the lower layer \(lowerTop - q1.tipRadius) mm under q1's edge")
        #expect(lowerTop - (A.slotGearBelowAxle + A.thickness / 2) >= gap)
        // The rim's edge, below the arbor, which lies `phaseArborSunk` in front of the inside face.
        #expect(L.moonCylinderRimHeight + L.phaseArborSunk - lowerBottom >= gap - 1e-9, "inside the rim with the arbor behind the disc")
        #expect(slotTop - L.phaseAxleRise(.rodOnFront) >= L.b0UnderDisc - 1e-9, "under the disc with the rod on the front")
        // The bridge, on the cheeks.
        #expect(A.bridgeAlong.upperBound - L.moonCheeksAlong.lowerBound >= 1, "the bridge rests on the cheeks")
        #expect(A.bridgeAlong.upperBound < L.moonHoldersAlong.lowerBound, "short of the piece between the holders")
        #expect(A.bridgeAlong.lowerBound < A.axisOut - A.studRadius && A.bridgeAlong.upperBound > A.axisOut + A.studRadius)
        #expect(slotTop - (L.moonCheekHeight + L.phaseArborSunk + A.bridgeThickness) >= gap)
        #expect(A.bridgeAlong.lowerBound - (A.q1Out + q1.thickness / 2 + 2 * q1.module) >= gap, "the bridge clear of q1")
        // Round the axis: the input gear inside the spacer, the two gears on the stud in its
        // opening, at the widest offset, and short of the sphere and the rim.
        // The spacer is a part-circle about a point `moonSpacerCenterOut` towards the sphere
        // (step 50): nearest the axis on the far side.
        let out = L.moonSpacerCenterOut
        #expect(L.moonSpacerRadii.lowerBound - out - A.inputGearSpec.tipRadius >= 0.3)
        let widest = A.axisOffset(sunDistanceInMoonDistances: Fraction(ReconstructionOptions.sunDistanceRange.lowerBound))
        let open = L.moonSpacerOpening / 2 * .pi / 180
        for end in [L.moonSpacerRadii.lowerBound, L.moonSpacerRadii.upperBound] {
            // The spacer's end, at the opening's edge on the pin gear's side.
            let corner = PlanePoint(x: -end * sin(open), y: out + end * cos(open))
            #expect(corner.distance(to: PlanePoint(x: -widest, y: A.axisOut)) - A.pinGearSpec.tipRadius >= gap, "the pin gear clear of the spacer's end")
            #expect(corner.distance(to: PlanePoint(x: 0, y: A.axisOut)) - A.slotGearSpec.tipRadius >= gap)
        }
        #expect(L.moonSphereRadiusOut - L.moonSphereHoleDiameter / 2 - (A.axisOut + A.pinGearSpec.tipRadius) >= gap)
    }
}
