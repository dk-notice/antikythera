import Foundation
import Mechanism
import Testing
@testable import Geometry

/// The back gears' teeth, drawn at their angles for a date, never cross: each meshing pair's teeth
/// sit in each other's gaps at every moment, as `BackGearAngles` and `LunarTable` set them at the
/// epoch; and the gears riding on the e3/e4 table hit nothing as it turns.
@Suite struct BackGearMeshTests {
    /// Moments spread over 500 BC to AD 2097 at an uneven step, so each pair is caught at many
    /// different places within a tooth, plus the epoch.
    static let moments: [Moment] = [CalendarDate("-204-05-12T13:21")!.moment] + (0..<240).map { k in
        let start = CalendarDate("-499-01-01")!.moment.julianDay
        return Moment(julianDay: start + Fraction(Int128(k) * 3_967_919, 1000))  // about 3,968 days apart
    }

    /// A gear's teeth outline turned to its angle and moved to its axis, in plate millimeters.
    static func teeth(_ label: String, at moment: Moment) -> [SIMD2<Double>] {
        let spec = GearSpec.back(label)!
        let angle = -BackGearAngles.angle(of: label, at: moment)  // the outline's turns are anticlockwise
        let center = LunarTable.center(of: label, at: moment)  // k1 and k2 go round with the table
        return GearShape.teeth(spec).map { p in
            SIMD2(center.x + p.x * cos(angle) - p.y * sin(angle), center.y + p.x * sin(angle) + p.y * cos(angle))
        }
    }

    /// Whether `p` is inside the closed polygon (ray casting).
    static func inside(_ p: SIMD2<Double>, _ polygon: [SIMD2<Double>]) -> Bool {
        var result = false
        var j = polygon.count - 1
        for i in polygon.indices {
            let a = polygon[i], b = polygon[j]
            if (a.y > p.y) != (b.y > p.y) && p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x {
                result.toggle()
            }
            j = i
        }
        return result
    }

    @Test func meshingTeethNeverCross() {
        let pairs = BackLayout.meshes + LunarTable.meshes
        #expect(pairs.count == 17)
        for (driver, driven) in pairs {
            let crossesAt = Self.moments.filter { moment in
                let a = Self.teeth(driver, at: moment), b = Self.teeth(driven, at: moment)
                // Each outline is tip, root, tip, root…: the tips are the even points.
                return a.enumerated().contains { $0.offset.isMultiple(of: 2) && Self.inside($0.element, b) }
                    || b.enumerated().contains { $0.offset.isMultiple(of: 2) && Self.inside($0.element, a) }
            }
            #expect(crossesAt.isEmpty, "\(driver) and \(driven) cross at \(crossesAt.count) of \(Self.moments.count) moments, first JD \(crossesAt.first.map { $0.julianDay.doubleValue } ?? 0)")
        }
    }

    /// k1 and k2 go round with the table, and the pin on k1 reaches back through k2's layer: none
    /// of them comes within reach of a gear or shaft it doesn't mesh with, at any moment. e4, in
    /// k1's layer on the same axis, is a toothed ring: k1 and k2 must stay inside its rim.
    @Test func tableGearsHitNothing() throws {
        let e = BackLayout.axis("e").position
        let e4Ring = try #require(SpokeLayout.back(for: GearSpec.back("e4")!)).rimInnerRadius
        let e6Tip = GearSpec.back("e6")!.tipRadius
        for moment in Self.moments {
            for (label, layer) in LunarTable.layers {
                let gear = GearSpec.back(label)!
                let center = LunarTable.center(of: label, at: moment)
                #expect(center.distance(to: e) + gear.tipRadius < e4Ring, "\(label) reaches e4's rim")
                // Every other gear in its layer, on another axis, except the one it meshes.
                for (other, otherLayer) in BackLayout.layers where otherLayer == layer {
                    let spec = GearSpec.back(other)!
                    let distance = center.distance(to: BackLayout.center(of: other))
                    guard BackLayout.axisName(of: other) != "e" else { continue }  // e5, e6: its meshing partners; e4 above
                    #expect(distance > gear.tipRadius + spec.tipRadius, "\(label) hits \(other)")
                }
                // Every shaft running through its layer, but e's, which it turns about.
                for axis in BackLayout.axes where axis.name != "e" && BackLayout.shaft(of: axis).contains(BackLayout.layerMiddles[layer]) {
                    #expect(center.distance(to: axis.position) > gear.tipRadius + BackLayout.shaftRadius,
                            "\(label) hits shaft \(axis.name)")
                }
            }
            // The pin, in k2's layer, passes clear of e6's teeth.
            #expect(LunarTable.pin(at: moment).distance(to: e) - LunarTable.pinRadius > e6Tip)
        }
        // The pin and k2's axle reach 0.8 mm behind k2, to within 0.1 mm of layer 8: anywhere on their circle
        // round e (out to k2's axis plus the pin's reach), no gear or shaft of layer 8 is there.
        let reach = LunarTable.k2Distance + PinAndSlot.pinDistance.doubleValue + PinAndSlot.axisOffset.doubleValue
            + LunarTable.pinRadius
        for (other, layer) in BackLayout.layers where layer == 8 {
            #expect(BackLayout.center(of: other).distance(to: e) - GearSpec.back(other)!.tipRadius > reach, "\(other)")
        }
        for axis in BackLayout.axes where axis.name != "e" && BackLayout.shaft(of: axis).contains(BackLayout.layerMiddles[8]) {
            #expect(axis.position.distance(to: e) - BackLayout.shaftRadius > reach, "shaft \(axis.name)")
        }
    }

    /// k1 and k2 fit their layers front to back: each no thicker than the layer it turns in.
    @Test func tableGearsFitTheirLayers() {
        for (label, layer) in LunarTable.layers {
            #expect(GearSpec.back(label)!.thickness <= BackLayout.layerThickness(layer), "\(label)")
        }
    }
}
