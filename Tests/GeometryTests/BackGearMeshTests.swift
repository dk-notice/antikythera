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
                    #expect(center.distance(to: axis.position) > gear.tipRadius + BackLayout.shaftRadius(of: axis.name),
                            "\(label) hits shaft \(axis.name)")
                }
            }
            // The pin, in k2's layer, passes clear of e6's teeth.
            #expect(LunarTable.pin(at: moment).distance(to: e) - LunarTable.pinRadius > e6Tip)
        }
        // The pin ends at k2's back face, so nothing of the table reaches layer 8 but k2's bracket
        // (`tableFixingsHitNothing`).
        #expect(LunarTable.bracketSpan.lowerBound > BackLayout.layerMiddles[8] + BackLayout.layerThickness(8) / 2)
    }

    /// What holds the table's parts (step 8e): k2's bracket behind k2 and the pin, out to its
    /// post, which runs forward past k2's edge to e4's back; e4's posts forward to e3's back, on
    /// e3's rim. They go round with the table, so anywhere on their circles round e nothing else
    /// at their depths may be: no gear of another axis, no shaft but e's own.
    @Test func tableFixingsHitNothing() throws {
        let e = BackLayout.axis("e").position
        let r = LunarTable.fixingDistance, post = LunarTable.postRadius
        // On e4's rim, outside k1's and k2's reach and e3's rim behind it.
        let e4 = try #require(SpokeLayout.back(for: GearSpec.back("e4")!))
        #expect(r - post > e4.rimInnerRadius && r + post < GearSpec.back("e4")!.rootRadius)
        let e3 = try #require(SpokeLayout.back(for: GearSpec.back("e3")!))
        #expect(r - post > e3.rimInnerRadius && r + post < GearSpec.back("e3")!.rootRadius)
        // The bracket a gap behind k2's back face, and the pin no further back than k2.
        #expect(LunarTable.k2BackFace - LunarTable.bracketSpan.upperBound >= 0.15)
        #expect(LunarTable.bracketPostSpan.upperBound <= BackLayout.middle(of: "e4") - GearSpec.back("e4")!.thickness / 2 + 1e-9)
        #expect(abs(LunarTable.e4PostSpan.upperBound - (BackLayout.middle(of: "e3") - GearSpec.back("e3")!.thickness / 2)) < 1e-9)
        // Each span runs back to front, as e3 is in front of e4 and e4 in front of k2's bracket.
        for span in [LunarTable.bracketSpan, LunarTable.bracketPostSpan, LunarTable.e4PostSpan] {
            #expect(span.upperBound - span.lowerBound > 0.1)
        }
        // Everything they sweep: the bracket out to its post's far edge, the posts round their circle.
        let reach = r + post
        let spans = [LunarTable.bracketSpan, LunarTable.bracketPostSpan, LunarTable.e4PostSpan]
        func overlaps(_ a: ClosedRange<Double>, _ b: ClosedRange<Double>) -> Bool {
            a.upperBound > b.lowerBound + 1e-9 && b.upperBound > a.lowerBound + 1e-9
        }
        for (other, layer) in BackLayout.layers {
            let spec = GearSpec.back(other)!
            let depth = (BackLayout.layerMiddles[layer] - spec.thickness / 2)...(BackLayout.layerMiddles[layer] + spec.thickness / 2)
            guard spans.contains(where: { overlaps($0, depth) }) else { continue }
            if BackLayout.axisName(of: other) == "e" {
                // A gear on e itself turns inside the fixings' circle: it must stay inside it (e4 they hold).
                guard other != "e4" else { continue }
                #expect(spec.tipRadius < r - post, "\(other) reaches the fixings")
            } else {
                #expect(BackLayout.center(of: other).distance(to: e) - spec.tipRadius > reach, "\(other) in the fixings' way")
            }
        }
        for axis in BackLayout.axes where axis.name != "e" && spans.contains(where: { overlaps($0, BackLayout.shaft(of: axis)) }) {
            #expect(axis.position.distance(to: e) - BackLayout.shaftRadius(of: axis.name) > reach, "arbor \(axis.name) in the fixings' way")
        }
        // On the table, k2's bracket post stands clear of k2's teeth, and its strip of the pin's circle
        // only behind it (the pin ends at k2's back face).
        #expect(r - post > LunarTable.k2Distance + GearSpec.back("k2")!.tipRadius)
    }

    /// k1 and k2 fit their layers front to back: each no thicker than the layer it turns in.
    @Test func tableGearsFitTheirLayers() {
        for (label, layer) in LunarTable.layers {
            #expect(GearSpec.back(label)!.thickness <= BackLayout.layerThickness(layer), "\(label)")
        }
    }
}
