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
    /// the same axis, is a toothed ring: k1, in its depth, must stay inside its rim; k2, which
    /// reaches past e4's inner edge as it is measured, stands behind it (step 47).
    @Test func tableGearsHitNothing() throws {
        let e = BackLayout.axis("e").position
        let e4Ring = try #require(SpokeLayout.ring(for: GearSpec.back("e4")!)).rimInnerRadius
        let e6Tip = GearSpec.back("e6")!.tipRadius
        for moment in Self.moments {
            for label in LunarTable.tableGears {
                let gear = GearSpec.back(label)!, depth = BackLayout.span(of: label)
                let center = LunarTable.center(of: label, at: moment)
                if Self.overlaps(BackLayout.span(of: "e4"), depth) {
                    #expect(center.distance(to: e) + gear.tipRadius < e4Ring, "\(label) reaches e4's rim")
                } else {
                    #expect(label == "k2", "only k2 stands behind e4")
                }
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

    /// The block seen on the CT beside k1 (step 47), and its peg, go round with the table: in
    /// the table's own frame (e at the origin, k1 straight up) the block stays inside e4's ring
    /// and clear of k1, whose depth it shares, and of e5; the peg, which reaches back past
    /// k2's depth, clear of k2 and the bridge, and anywhere on its circle round e clear of every
    /// gear on another axis at its depth. Distances are to the nearest point of each rectangle.
    @Test func theBlockBesideK1HitsNothing() {
        /// A rectangle `across` by `along` at the block's middle, turned as the block is.
        struct Box {
            let center: SIMD2<Double>, turn: Double, across: Double, along: Double
            /// A point in the box's own frame.
            func local(_ p: SIMD2<Double>) -> SIMD2<Double> {
                let d = p - center
                return SIMD2(d.x * cos(turn) - d.y * sin(turn), d.x * sin(turn) + d.y * cos(turn))
            }
            /// How far `p` is from the box's nearest point (0 inside).
            func distance(to p: SIMD2<Double>) -> Double {
                let q = local(p), dx = max(abs(q.x) - across / 2, 0), dy = max(abs(q.y) - along / 2, 0)
                return (dx * dx + dy * dy).squareRoot()
            }
            /// How far its farthest corner is from `p`.
            func reach(from p: SIMD2<Double>) -> Double {
                let q = local(p)
                let dx = abs(q.x) + across / 2, dy = abs(q.y) + along / 2
                return (dx * dx + dy * dy).squareRoot()
            }
        }
        let middle = LunarTable.blockDegrees * .pi / 180
        let center = SIMD2(LunarTable.blockDistance * sin(middle), LunarTable.blockDistance * cos(middle))
        let turn = (LunarTable.blockDegrees + LunarTable.blockTurn) * .pi / 180
        let block = Box(center: center, turn: turn, across: LunarTable.blockWidth, along: LunarTable.blockLength)
        let peg = Box(center: center, turn: turn, across: LunarTable.pegAcross, along: LunarTable.pegAlong)
        let k1 = SIMD2(0, LunarTable.k1Distance), k2 = SIMD2(0, LunarTable.k2Distance)
        #expect(Self.overlaps(LunarTable.blockSpan, BackLayout.span(of: "k1")), "beside k1, at its depth")
        #expect(block.reach(from: .zero) < GearSpec.back("e4")!.rimInnerRadius! - 1, "inside e4's ring")
        #expect(block.distance(to: .zero) > GearSpec.back("e5")!.tipRadius + 1, "clear of e5")
        #expect(block.distance(to: k1) > GearSpec.back("k1")!.tipRadius + 0.5, "clear of k1")
        #expect(Self.overlaps(LunarTable.pegSpan, BackLayout.span(of: "k2")), "the peg reaches k2's depth")
        #expect(peg.distance(to: k2) > GearSpec.back("k2")!.tipRadius + 0.5, "the peg clear of k2")
        // The bridge: a strip along +y from e, `bridgeWidth` wide, from past the stud to the lug.
        let bridgeFar = LunarTable.lugDistance + LunarTable.lugLength / 2, bridgeNear = LunarTable.k2Distance - LunarTable.bridgeWidth / 2
        let bridge = Box(center: SIMD2(0, (bridgeFar + bridgeNear) / 2), turn: 0, across: LunarTable.bridgeWidth, along: bridgeFar - bridgeNear)
        let pegCorners = [(-1.0, -1.0), (1, -1), (1, 1), (-1, 1)].map { sx, sy in
            let x = sx * LunarTable.pegAcross / 2, y = sy * LunarTable.pegAlong / 2
            return center + SIMD2(x * cos(turn) + y * sin(turn), -x * sin(turn) + y * cos(turn))
        }
        #expect(pegCorners.allSatisfy { bridge.distance(to: $0) > 0.5 }, "the peg clear of the bridge")
        // Anywhere on its circle round e, nothing on another axis at its depth comes near it.
        let reach = peg.distance(to: .zero)...peg.reach(from: .zero)
        let e = BackLayout.axis("e").position
        for other in BackLayout.layers.keys where BackLayout.axisName(of: other) != "e" && Self.overlaps(BackLayout.span(of: other), LunarTable.pegSpan) {
            let distance = e.distance(to: BackLayout.center(of: other)), tip = GearSpec.back(other)!.tipRadius
            #expect(distance - tip > reach.upperBound || distance + tip < reach.lowerBound, "the peg sweeps \(other)")
        }
        for axis in BackLayout.axes where axis.name != "e" && Self.overlaps(BackLayout.shaft(of: axis), LunarTable.pegSpan) {
            #expect(e.distance(to: axis.position) - BackLayout.shaftRadius(of: axis.name) > reach.upperBound, "the peg sweeps shaft \(axis.name)")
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
        // The slot as drawn: its walls, the outline's points along it, as far apart as the CT's
        // 1.8 ± 0.15 mm allows while a tooth's root, 1.645 mm, still holds it (step 50).
        let walls = open.outer.filter { $0.y > slot.lowerBound - 1e-9 && $0.y < slot.upperBound && abs($0.x) < 1.5 }.map(\.x)
        let drawn = walls.max()! - walls.min()!
        #expect(abs(drawn - width) < 1e-9 && drawn < 2 * k2.rootRadius * sin(.pi / Double(k2.teeth)))
        #expect(abs(drawn - 1.8) <= 0.15 + 0.02, "k2's slot \(drawn) mm wide, 1.8 ± 0.15 on the CT")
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
