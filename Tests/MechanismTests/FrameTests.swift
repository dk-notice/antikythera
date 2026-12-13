import Foundation
import Testing
@testable import Mechanism

/// The frame fits (step 22): the Main Plate between m1 and m2, every arbor held in it, b1's
/// brackets over its teeth and its spacers under its rim, clear of every part that turns beside
/// them, and the spacer under d2 clear of the gears it passes.
@Suite struct FrameTests {
    /// Points along a spacer's strip (round b1, or d for d's spacer): both edges and the middle,
    /// every half degree, ends included.
    static func outline(from: Double, to: Double, radii: ClosedRange<Double>, at center: PlanePoint) -> [PlanePoint] {
        let steps = Int(((to - from) * 2).rounded(.up))
        return (0...steps).flatMap { i in
            let degrees = from + (to - from) * Double(i) / Double(steps)
            return [radii.lowerBound, (radii.lowerBound + radii.upperBound) / 2, radii.upperBound].map {
                center.moved($0, clockwiseFromTwelve: degrees)
            }
        }
    }

    /// Points round a bracket's footprint (foot and lip), every 0.25 mm along its edges.
    static func outline(of bracket: Frame.Bracket) -> [PlanePoint] {
        let w = Frame.bracketWidth / 2, near = Frame.lipInner, far = bracket.footOuter
        let across = stride(from: -w, through: w, by: 0.25), along = stride(from: near, through: far, by: 0.25)
        let local = across.flatMap { [($0, near), ($0, far)] } + along.flatMap { [(-w, $0), (w, $0)] }
        let a = bracket.direction * .pi / 180
        // Turned clockwise (seen from the front) from 12 o'clock to the bracket's direction.
        return local.map { x, y in PlanePoint(x: x * cos(a) + y * sin(a), y: -x * sin(a) + y * cos(a)) }
    }

    static var spacerPoints: [(name: String, point: PlanePoint)] {
        Frame.spacers.flatMap { s in outline(from: s.from, to: s.to, radii: s.radii, at: BackLayout.axis("b").position).map { (s.name, $0) } }
    }
    static var bracketPoints: [(name: String, point: PlanePoint)] {
        Frame.brackets.flatMap { b in outline(of: b).map { (b.name, $0) } }
    }

    /// The gears and shafts in a span of depth: each gear's tip circle and each shaft's circle.
    static func circles(in span: ClosedRange<Double>) -> [(name: String, center: PlanePoint, radius: Double)] {
        let gears = BackLayout.layers.keys.compactMap { label -> (String, PlanePoint, Double)? in
            guard let spec = GearSpec.back(label) else { return nil }
            guard BackLayout.span(of: label).overlaps(span) else { return nil }
            return (label, BackLayout.center(of: label), spec.tipRadius)
        }
        let shafts = BackLayout.axes.filter { BackLayout.shaft(of: $0).overlaps(span) }.map { ("arbor \($0.name)", $0.position, BackLayout.shaftRadius(of: $0.name)) }
        return gears + shafts
    }

    /// The Main Plate stands between m1 and m2, where the 2008 diagram draws it [F2008-SI
    /// Fig. 14]: b1 and seven gears in front of it, every other back gear behind it, none cutting
    /// into it (faces may touch, as in the fragment; step 33).
    @Test func mainPlateStandsBetweenM1AndM2() {
        let inFront: Set<String> = ["b1", "b2", "c1", "c2", "d1", "l1", "l2", "m1"]
        for label in BackLayout.layers.keys {
            let span = BackLayout.span(of: label)
            if inFront.contains(label) {
                #expect(span.lowerBound >= BackLayout.mainPlateFront - 1e-9, "\(label)")
            } else {
                #expect(span.upperBound <= BackLayout.mainPlateBack + 1e-9, "\(label)")
            }
        }
        #expect(BackLayout.backPlateFront < BackLayout.mainPlateBack)
    }

    /// Every arbor runs into the Main Plate, which holds it, but f's, which runs back into the
    /// back plate; those that pass through the Main Plate or end at its back face have a hole, and
    /// the rest end half way in.
    @Test func everyArborIsHeldByTheMainPlate() {
        let plate = BackLayout.mainPlateBack...BackLayout.mainPlateFront
        let backPlate = BackLayout.backPlateMiddle
        #expect(BackLayout.heldByBackPlate == ["f"])
        for axis in BackLayout.axes {
            let shaft = BackLayout.shaft(of: axis)
            if BackLayout.heldByBackPlate.contains(axis.name) {
                #expect(shaft.lowerBound == backPlate && !shaft.overlaps(plate), "arbor \(axis.name)")
                continue
            }
            #expect(shaft.overlaps(plate) && shaft.upperBound > plate.lowerBound + 0.5, "arbor \(axis.name)")
            #expect(shaft.upperBound != plate.upperBound, "arbor \(axis.name) ends on the plate's front face")
            let p = axis.position, m = Frame.mainPlate
            #expect(p.x > m.minX && p.x < m.maxX && p.y > m.minY && p.y < m.maxY, "arbor \(axis.name) off the plate")
        }
        let holes = Set(Frame.mainPlateHoles.map(\.name))
        #expect(holes == ["b", "c", "d", "l", "m"])
        // The fixed tube stands on the plate's front face [F2021-SI p.49].
        #expect(FrontGearLayout.tubeStart(.fixed) == BackLayout.mainPlateFront)
    }

    /// Each arbor, along its whole length as drawn, passes clear of every gear on another axis in
    /// the depths it runs through (it runs further than its own gears' layers since step 22).
    @Test func arborsPassClearOfOtherGears() {
        for axis in BackLayout.axes {
            let shaft = BackLayout.shaft(of: axis)
            let depth = (shaft.lowerBound + 1e-6)...(shaft.upperBound - 1e-6)
            for circle in Self.circles(in: depth) where !circle.name.hasPrefix("arbor") && BackLayout.axisName(of: circle.name) != axis.name {
                #expect(circle.center.distance(to: axis.position) > circle.radius + BackLayout.shaftRadius(of: axis.name),
                        "arbor \(axis.name) passes through \(circle.name)")
            }
        }
    }

    /// Every back gear's axis stands on the Main Plate, which is narrower and shorter than the back
    /// plate, and every gear lies within its width. A gear may overhang its ends, since only the
    /// arbor needs a bearing in it (owner, 2026-12-12): today only h1, below, by about 4.9 mm.
    @Test func backGearsStandOnThePlateAndMayOverhangItsEnds() {
        let m = Frame.mainPlate
        var overhanging: [String: Double] = [:]
        for label in BackLayout.layers.keys {
            let c = BackLayout.center(of: label), r = GearSpec.back(label)!.tipRadius
            #expect(c.x - r > m.minX && c.x + r < m.maxX, "\(label) past the plate's side edge")
            #expect(c.y > m.minY && c.y < m.maxY, "\(label)'s axis off the plate")
            let past = max(m.minY - (c.y - r), (c.y + r) - m.maxY)
            if past > 0 { overhanging[label] = past }
        }
        #expect(Set(overhanging.keys) == ["h1"], "\(overhanging)")
        #expect(abs((overhanging["h1"] ?? 0) - 4.9) < 0.3, "h1 overhangs the lower end about 4.9 mm")
    }

    /// The brackets' lips reach in over b1's teeth, from outside its tips to inside them but
    /// outside its root circle; their uprights stand clear of the tips; each stands on the Main
    /// Plate, its foot lower than the lip and its rivets inside the foot, and the lip rests on b1's front face.
    @Test func bracketsHoldDownB1sTeeth() {
        let b1 = GearSpec.b1
        #expect(Frame.lipInner > b1.rootRadius && Frame.lipInner < b1.tipRadius)
        #expect(Frame.upright.lowerBound > b1.tipRadius)
        #expect(Frame.footSpan.lowerBound == BackLayout.mainPlateFront && Frame.uprightSpan.lowerBound == BackLayout.mainPlateFront)
        #expect(Frame.footSpan.upperBound < Frame.lipSpan.lowerBound, "the foot lies low, outside b1's tips")
        #expect(Frame.lipSpan.lowerBound == b1.thickness / 2)
        #expect(Frame.uprightSpan.upperBound == Frame.lipSpan.upperBound)
        for bracket in Frame.brackets {
            #expect(bracket.footOuter > Frame.upright.upperBound, "\(bracket.name)")
            for r in bracket.rivets {
                #expect(r - Frame.rivetDiameter / 2 > Frame.upright.upperBound && r + Frame.rivetDiameter / 2 < bracket.footOuter,
                        "\(bracket.name)'s rivet at \(r) mm")
            }
        }
        #expect(Frame.brackets.count == 4 && Frame.spacers.count == 5 && Frame.spacers.filter(\.isRiveted).count == 3)
    }

    /// The lips pass over everything standing on b1's front: no pillar reaches out under them as
    /// b1 turns. And they keep clear of a1 at 3 o'clock, whose teeth meet b1's there.
    @Test func bracketsClearThePillarsAndTheCrank() {
        for pillar in FrontLayout.longPillars + FrontLayout.shortPillars {
            // The pillar's footprint's farthest corner from b1's center.
            let r = pillar.position.distance(to: PlanePoint(x: 0, y: 0))
            let farthest = ((r + pillar.depth / 2) * (r + pillar.depth / 2) + pillar.width * pillar.width / 4).squareRoot()
            #expect(farthest < Frame.lipInner, "\(pillar.name) reaches \(farthest) mm out")
        }
        // a1's disc, from the front: out beyond its tips on the line to 3 o'clock, as wide as its
        // diameter. The brackets reach in front of b1, where a1 is.
        let a1 = Crank.a1
        for (name, p) in Self.bracketPoints where p.x > Crank.tipsOut - 1 {
            #expect(abs(p.y) > a1.tipRadius + 1, "\(name) meets a1 at \(p)")
        }
    }

    /// The spacers form one ring where Fragment A's CT has them [PAK2018]: 51 to 58 mm from b,
    /// under the inner edge of b1's 7.8 mm rim [FJ2012 §2.6] and reaching inside it, the riveted
    /// ones 4 to 5 mm across and the others 2 to 3, end to end without overlapping, each end
    /// its ends inside its reading there and within 15° of it, filling the depth from the Main Plate to b1's back.
    @Test func spacersFormOneRingUnderB1sInnerRim() {
        let rimInner = GearSpec.b1.rootRadius - 7.8
        let onTheCT: [String: (from: Double, to: Double)] = [
            "b1 spacer upper left": (280, 332), "b1 spacer left": (255, 310), "b1 spacer lower": (136, 235),
            "b1 spacer right": (77, 135), "b1 spacer upper right": (50, 82),
        ]  // [PAK2018], measured 2026-12-11
        for spacer in Frame.spacers {
            #expect(spacer.radii.lowerBound >= 51 && spacer.radii.upperBound <= 58, "\(spacer.name)")
            #expect(spacer.radii.lowerBound < rimInner && spacer.radii.upperBound > rimInner, "\(spacer.name) isn't under the rim's inner edge")
            let across = spacer.radii.upperBound - spacer.radii.lowerBound
            #expect(spacer.isRiveted ? (4...5).contains(across) : (2...3).contains(across), "\(spacer.name) is \(across) mm across")
            #expect(spacer.from < spacer.to)
            let found = onTheCT[spacer.name]!
            // The readings overlap by up to 30° where the strips are drawn meeting half way.
            #expect(spacer.from >= found.from - 1e-9 && spacer.to <= found.to + 1e-9, "\(spacer.name) runs past its reading on the CT")
            #expect(spacer.from - found.from <= 15 && found.to - spacer.to <= 15, "\(spacer.name)")
        }
        let ordered = Frame.spacers.sorted { $0.from < $1.from }
        for (a, b) in zip(ordered, ordered.dropFirst()) { #expect(a.to <= b.from, "\(a.name) and \(b.name) overlap") }
        #expect(Frame.spacerSpan == BackLayout.mainPlateFront...(-GearSpec.b1.thickness / 2))
        // Each bracket within the CT reading's ± 1.5° of a direction found there.
        for bracket in Frame.brackets {
            #expect([66.5, 116, 234, 303.5].contains { abs($0 - bracket.direction) <= 1.5 }, "\(bracket.name) at \(bracket.direction)°")
        }
    }

    /// The gears in front of the Main Plate turn in the depth of the spacers and the brackets' feet:
    /// none of them, and none of their shafts, reaches a spacer or a bracket.
    @Test func spacersAndBracketsClearTheGearsInFrontOfThePlate() {
        let depth = BackLayout.mainPlateFront...(-GearSpec.b1.thickness / 2 - 1e-6)
        let circles = Self.circles(in: depth)
        #expect(Set(circles.map(\.name)).isSuperset(of: ["m1", "l2", "c1", "d1", "b2"]))
        for (part, p) in Self.spacerPoints + Self.bracketPoints {
            for circle in circles where circle.center.distance(to: p) <= circle.radius + 0.3 {
                Issue.record("\(part) meets \(circle.name) at \(p)")
            }
        }
    }

    /// The bridge over d1 (step 47): its supports flank d1 on the plate and clear every gear and
    /// shaft at their depth, b1's spacers and brackets; its lost top passes in front of d1 and
    /// behind b1, clear of the gears beside it (c1, b2); its legs stand on the supports.
    @Test func bridgeOverD1ClearsWhatTurnsBesideIt() {
        typealias B = BridgeOverD1
        #expect(B.supportSpan.lowerBound == BackLayout.mainPlateFront, "the supports stand on the plate")
        #expect(B.topSpan.lowerBound > BackLayout.span(of: "d1").upperBound, "the top in front of d1")
        #expect(B.topSpan.upperBound < -GearSpec.b1.thickness / 2 - 0.2, "the top behind b1")
        #expect(B.legSpan.upperBound - B.legSpan.lowerBound > 0, "the legs reach down to the supports")
        #expect(abs(B.supportSpans[1].upperBound - B.supportSpans[0].lowerBound - B.length) < 1e-9)
        for insert in B.insertSpans {
            #expect(B.supportSpans.contains { $0.lowerBound < insert.lowerBound && insert.upperBound < $0.upperBound }, "each leg on a support")
        }
        func edge(_ along: ClosedRange<Double>, _ across: ClosedRange<Double>) -> [PlanePoint] {
            let corners = B.footprint(along: along, across: across)
            return corners.indices.flatMap { i -> [PlanePoint] in
                let a = corners[i], b = corners[(i + 1) % 4], n = Int((a.distance(to: b) / 0.25).rounded(.up))
                return (0...n).map { k in
                    let t = Double(k) / Double(n)
                    return PlanePoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
                }
            }
        }
        func inside(_ span: ClosedRange<Double>) -> ClosedRange<Double> { (span.lowerBound + 1e-6)...(span.upperBound - 1e-6) }
        let pieces = B.supportSpans.map { ("support", edge($0, B.acrossSpan), B.supportSpan) }
            + [("top", edge(B.alongSpan, B.acrossSpan), B.topSpan)]
            + B.insertSpans.map { ("leg", edge($0, B.insertAcross), B.legSpan) }
        #expect(Set(Self.circles(in: inside(B.supportSpan)).map(\.name)).isSuperset(of: ["d1", "c2"]))
        #expect(Self.circles(in: inside(B.topSpan)).contains { $0.name == "c1" })
        for (name, points, span) in pieces {
            for p in points {
                for circle in Self.circles(in: inside(span)) where circle.center.distance(to: p) <= circle.radius + 0.3 {
                    Issue.record("the bridge's \(name) meets \(circle.name) at \(p)")
                }
            }
        }
        // b1's spacers and brackets stand on the plate in the supports' depth.
        let nearest = Frame.spacers.map(\.radii.lowerBound).min()!
        for (_, points, _) in pieces.filter({ $0.0 == "support" }) {
            #expect(points.allSatisfy { $0.distance(to: BackLayout.axis("b").position) < nearest - 0.3 }, "inside the spacers' ring")
            #expect(points.allSatisfy { p in Self.bracketPoints.allSatisfy { $0.point.distance(to: p) > 0.3 } }, "clear of the brackets")
        }
    }

    /// The spacer under d2 fills the depth from the Main Plate's back to d2's front, under d2's
    /// rim, and clears every other gear and shaft in that depth: e1 turns beside it, in its opening.
    @Test func dSpacerClearsWhatTurnsBesideIt() {
        let d2 = GearSpec.back("d2")!
        #expect(Frame.dSpacerSpan.upperBound == BackLayout.mainPlateBack)
        #expect(Frame.dSpacerSpan.lowerBound == BackLayout.middle(of: "d2") + d2.thickness / 2)
        // Under d2's teeth, and round arbor d, about its own center off d's.
        let offset = Frame.dSpacerCenter.distance(to: BackLayout.axis("d").position)
        #expect(Frame.dSpacerRadii.upperBound + offset < d2.rootRadius)
        #expect(Frame.dSpacerRadii.lowerBound - offset > BackLayout.shaftRadius(of: "d") + 0.3)
        let arc = Frame.dSpacerArc
        let points = Self.outline(from: arc.from, to: arc.to, radii: Frame.dSpacerRadii, at: Frame.dSpacerCenter)
        let depth = (Frame.dSpacerSpan.lowerBound + 1e-6)...(Frame.dSpacerSpan.upperBound - 1e-6)
        let circles = Self.circles(in: depth).filter { $0.name != "arbor d" }
        #expect(circles.contains { $0.name == "e1" })
        for p in points {
            for circle in circles where circle.center.distance(to: p) <= circle.radius + 0.3 {
                Issue.record("d2 spacer meets \(circle.name) at \(p)")
            }
        }
    }
}
