import Foundation
import Mechanism
import Testing
import simd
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

    /// k1 and k2 go round with the table, and the pin on k1 reaches back through k2's depth: none
    /// of them comes within reach of a gear or shaft it doesn't mesh with, at any moment. e4, on
    /// the same axis, is a toothed ring: k1 and k2 must stay inside its rim.
    @Test func tableGearsHitNothing() throws {
        let e = BackLayout.axis("e").position
        let e4Ring = try #require(SpokeLayout.ring(for: GearSpec.back("e4")!)).rimInnerRadius
        let e6Tip = GearSpec.back("e6")!.tipRadius
        for moment in Self.moments {
            for label in LunarTable.tableGears {
                let gear = GearSpec.back(label)!, depth = BackLayout.span(of: label)
                let center = LunarTable.center(of: label, at: moment)
                #expect(center.distance(to: e) + gear.tipRadius < e4Ring, "\(label) reaches e4's rim")
                // Every other gear on another axis whose depth it shares (e's own: below).
                for other in BackLayout.layers.keys where BackLayout.axisName(of: other) != "e" && Self.overlaps(BackLayout.span(of: other), depth) {
                    let distance = center.distance(to: BackLayout.center(of: other))
                    #expect(distance > gear.tipRadius + GearSpec.back(other)!.tipRadius, "\(label) hits \(other)")
                }
                // Every shaft running through its depth, but e's, which it turns about.
                for axis in BackLayout.axes where axis.name != "e" && Self.overlaps(BackLayout.shaft(of: axis), depth) {
                    #expect(center.distance(to: axis.position) > gear.tipRadius + BackLayout.shaftRadius(of: axis.name),
                            "\(label) hits shaft \(axis.name)")
                }
            }
            // The pin, in k2's depth, passes clear of e6's teeth.
            #expect(LunarTable.pin(at: moment).distance(to: e) - LunarTable.pinRadius > e6Tip)
        }
    }

    /// No gear but b1 has spokes, and Geometry leaves only these open inside their teeth: e4, a
    /// ring on e3, and the Circular Plate's fixed 56 and three output gears, rings round the
    /// tubes (step 34). A gear given openings there to show what is behind it, as gears with
    /// roots of 12 mm or more were before step 34, fails here. (The App also cuts a hole for a
    /// tube or a stud's hub in some gears; that isn't seen here.)
    @Test func onlyB1HasSpokesAndOnlyTheRingsAreOpen() {
        let rings = Set(["e4", "fixed gear 56"] + FrontGearing.superiorPlanets.map { FrontGearing.superiorTrain($0).output })
        for gear in GearSpec.back + FrontGearing.gears.map(\.spec) where gear.label != "b1" {
            #expect(gear.spokes == 0, "\(gear.label)")
            #expect((SpokeLayout.ring(for: gear) != nil) == rings.contains(gear.label), "\(gear.label)")
        }
    }

    /// Whether two depths overlap by more than a touch.
    static func overlaps(_ a: ClosedRange<Double>, _ b: ClosedRange<Double>) -> Bool {
        a.upperBound > b.lowerBound + 1e-9 && b.upperBound > a.lowerBound + 1e-9
    }

    /// What holds k2 (step 33): its bridge behind k2 and the pin, out to its lug, which stands on
    /// e4's rim and runs forward past k2's edge to e4's back face. They go round with the table,
    /// so anywhere on their circle round e nothing else at their depths may be: no gear of another
    /// axis, no shaft but e's own. The bridge stays in front of the back plate.
    @Test func tableFixingsHitNothing() throws {
        let e = BackLayout.axis("e").position
        let lug = LunarTable.lugReach
        // On e4's rim, outside k2's reach.
        let e4 = try #require(SpokeLayout.ring(for: GearSpec.back("e4")!))
        #expect(lug.lowerBound > e4.rimInnerRadius && lug.upperBound < GearSpec.back("e4")!.rootRadius)
        #expect(lug.lowerBound > LunarTable.k2Distance + GearSpec.back("k2")!.tipRadius)
        // The bridge a gap behind k2's back face (the pin ends there), the lug on e4's back face.
        #expect(LunarTable.k2BackFace - LunarTable.bridgeSpan.upperBound >= 0.15)
        #expect(abs(LunarTable.lugSpan.upperBound - BackLayout.span(of: "e4").lowerBound) < 1e-9)
        #expect(LunarTable.lugSpan.lowerBound == LunarTable.bridgeSpan.lowerBound)
        #expect(LunarTable.bridgeSpan.lowerBound > BackLayout.backPlateFront + 0.5)
        // Each span runs back to front.
        let spans = [LunarTable.bridgeSpan, LunarTable.lugSpan]
        for span in spans { #expect(span.upperBound - span.lowerBound > 0.1) }
        // Everything they sweep: out to the lug's far corners.
        for other in BackLayout.layers.keys where spans.contains(where: { Self.overlaps($0, BackLayout.span(of: other)) }) {
            let spec = GearSpec.back(other)!
            if BackLayout.axisName(of: other) == "e" {
                // A gear on e itself turns inside the lug's circle (e4 the lug stands on).
                guard other != "e4" else { continue }
                #expect(spec.tipRadius < lug.lowerBound, "\(other) reaches the lug")
            } else {
                #expect(BackLayout.center(of: other).distance(to: e) - spec.tipRadius > lug.upperBound, "\(other) in the bridge's way")
            }
        }
        for axis in BackLayout.axes where axis.name != "e" && spans.contains(where: { Self.overlaps($0, BackLayout.shaft(of: axis)) }) {
            #expect(axis.position.distance(to: e) - BackLayout.shaftRadius(of: axis.name) > lug.upperBound, "arbor \(axis.name) in the bridge's way")
        }
    }

    /// k2's slot runs out through its rim, and the lost piece that closed it carries the one
    /// tooth the slot took [W2005b p.61]: gear and piece together are a whole 50-tooth gear with
    /// a closed slot, no tooth cut short and nothing drawn twice.
    @Test func k2AndItsClosingPieceMakeAWholeGear() {
        let k2 = GearSpec.back("k2")!, slot = LunarTable.slot, width = LunarTable.slotWidth
        let open = GearShape.outline(for: k2, openSlotFrom: slot.lowerBound, width: width)
        let piece = GearShape.closingPiece(for: k2, from: slot.upperBound, width: width)
        let whole = Outline(outer: GearShape.teeth(k2)).area - width * (slot.upperBound - slot.lowerBound)
        #expect(abs(open.area + piece.area - whole) < 1e-9)
        #expect(piece.outer.contains { abs(simd_length($0) - k2.tipRadius) < 1e-9 })
        #expect(!open.outer.contains { abs($0.x) < width / 2 && $0.y > slot.upperBound })
    }

    /// k1 and k2 stand beside the gears they mesh, k1 behind e3, the table it rides on, and one
    /// behind the other: they overlap in plan, as k1 does e6 and k2 does e5.
    @Test func tableGearsStandBesideTheGearsTheyMesh() {
        func span(_ gear: String) -> ClosedRange<Double> { BackLayout.span(of: gear) }
        for (gear, partner) in [("k1", "e5"), ("k2", "e6")] {
            let shared = min(span(gear).upperBound, span(partner).upperBound) - max(span(gear).lowerBound, span(partner).lowerBound)
            #expect(shared >= min(GearSpec.back(gear)!.thickness, GearSpec.back(partner)!.thickness) - 0.11, "\(gear) ~ \(partner)")
        }
        #expect(span("k1").upperBound <= span("e3").lowerBound)
        for (front, back) in [("k1", "k2"), ("k1", "e6"), ("e5", "k2")] {
            #expect(!Self.overlaps(span(front), span(back)) && span(front).lowerBound >= span(back).upperBound - 1e-9, "\(front) and \(back)")
        }
    }
}
