import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer
import Geometry
import simd

/// The front dial's parts lie in layers front to back (`FrontDial`). Each turns about the center
/// on its own, so two parts can meet only if their depths overlap where their reaches do: each
/// layer must be clear of the next, at every date, with every combination of the optional
/// pointers (the 354 ring's lunar-day pointer, the Dragon Hand).
@MainActor @Suite struct FrontDialStackTests {
    /// A part's depth from its back to its front, in millimeters.
    struct Layer {
        let name: String
        let back: Double
        let front: Double
    }

    static func layers(lunarDay: Bool, dragonHand: Bool) -> [Layer] {
        let lifts = FrontDial.lifts(lunarDay: lunarDay, dragonHand: dragonHand)
        func centered(_ name: String, _ middle: Double, _ thickness: Double) -> Layer {
            Layer(name: name, back: middle - thickness / 2, front: middle + thickness / 2)
        }
        let mercuryFace = FrontDial.ringFront
        // The golden sphere sits on the Sun's pointer: one part, from the pointer's back to the sphere's top.
        // (The rays lie within this layer: `sunRaysLieInTheSunsLayerOnFourArmedRings`.)
        let sun = centered("sun pointer", FrontDial.sunMiddle, FrontDialLayout.sunPointer.thickness)
        let sphere = centered("little golden sphere", FrontDial.sunSphereMiddle, FrontDialLayout.sunSphereDiameter)
        var layers = [Layer(name: "stones", back: mercuryFace, front: mercuryFace + FrontDialLayout.stoneHeight),
                      centered("date pointer", FrontDial.dateMiddle, FrontDialLayout.datePointer.thickness),
                      Layer(name: "sun pointer and golden sphere", back: sun.back, front: sphere.front)]
        if lunarDay { layers.append(centered("lunar-day pointer", FrontDial.lunarDayMiddle, FrontDialLayout.lunarDayPointer.thickness)) }
        if dragonHand {
            layers.append(centered("dragon hand", FrontDial.dragonMiddle + lifts.dragonHand, FrontDialLayout.dragonHand.thickness))
        }
        // The Moon phase cylinder and what is in it: its rim the lowest, then b0, q1 and the
        // phase sphere on its arbor. (Its spacer reaches lower, on purpose:
        // `spacerRunsAHairAboveThePartBelow`.)
        // Its top is the sphere's on the rod across the front, the higher of the two arrangements.
        let inside = FrontDial.cylinderBack + lifts.moon
        layers.append(Layer(name: "moon's parts", back: inside - FrontDial.moonReach,
                            front: FrontDial.phaseAxleMiddle(.rodOnFront) + lifts.moon + FrontDialLayout.moonSphereDiameter / 2))
        return layers
    }

    /// Every layer at least a gap clear of the one below it, in each of the four combinations; the
    /// stones lie on the rings, all at one depth.
    @Test(arguments: [(false, false), (true, false), (false, true), (true, true)])
    func layersAreClearOfEachOther(_ fitted: (lunarDay: Bool, dragonHand: Bool)) {
        let layers = Self.layers(lunarDay: fitted.lunarDay, dragonHand: fitted.dragonHand)
        for (lower, upper) in zip(layers, layers.dropFirst()) {
            #expect(upper.back - lower.front > FrontDial.gap - 1e-9, "\(upper.name) over \(lower.name)")
        }
        #expect(FrontDial.displayOrder.last == "mercury")
    }

    /// The Sun's rays (step 42) lie in the Sun pointer's layer: a gap above the Date pointer,
    /// and under the golden sphere's top. And each ring hangs on
    /// four arms, a quarter turn apart [F2021 Fig. 5c, d]: behind Venus's ring, outside its hub,
    /// the mesh lies along the four quarter directions and nowhere else.
    @Test func sunRaysLieInTheSunsLayerOnFourArmedRings() {
        let half = FrontDialLayout.sunPointer.thickness / 2
        let dateFront = FrontDial.dateMiddle + FrontDialLayout.datePointer.thickness / 2
        #expect(FrontDial.sunRaysMiddle - half - dateFront > FrontDial.gap - 1e-9)
        #expect(FrontDial.sunRaysMiddle + half < FrontDial.sunSphereTop)
        let behind = FrontDial.heldRing("venus").positions.filter {
            Double($0.z) < -FrontDial.ringThickness / 2 - 1e-4 && Double(simd_length(SIMD2($0.x, $0.y))) > FrontDial.hub("venus").upperBound + 0.5
        }
        var quarters = Set<Int>()
        for p in behind {
            let degrees = Double(atan2(p.x, p.y)) * 180 / .pi
            let quarter = (degrees / 90).rounded()
            // Within the arm's half width of the quarter's direction, as seen from the center.
            #expect(abs(Double(simd_length(SIMD2(p.x, p.y))) * sin((degrees - quarter * 90) * .pi / 180)) < FrontDial.armWidth / 2 + 1e-3)
            quarters.insert((Int(quarter) + 4) % 4)
        }
        #expect(quarters == [0, 1, 2, 3])
    }

    /// With neither optional pointer fitted, the Sun's and Moon's parts aren't lifted. (The
    /// default fits the Dragon Hand, so this is the stack without it, not the default's.)
    @Test func defaultStackIsNotLifted() {
        let lifts = FrontDial.lifts(lunarDay: false, dragonHand: false)
        #expect(lifts.dragonHand == 0 && lifts.moon == 0)
    }

    /// The Dragon Hand and the eclipse-limit triangles are drawn only when the hand is fitted: the
    /// hand and the nodes' tube that carries it with the central parts, the triangles with the display.
    @Test func handAndTrianglesOnlyWhenFitted() throws {
        let dial = try FrontDial(renderer: try FrameRenderer())
        let moment = try #require(CalendarDate("-204-12-20T00:54")).moment
        var bare = ReconstructionOptions.standard
        bare.dragonHand = false
        #expect(dial.items(at: moment, options: .standard).count == dial.items(at: moment, options: bare).count + 2)
        #expect(dial.displayItems(at: moment, options: .standard).count == dial.displayItems(at: moment, options: bare).count + 1)
    }

    /// The lunar-day pointer's hub rides on the tube passing through it, the nodes' with the
    /// Dragon Hand fitted (without it the nodes' tube isn't drawn), else the mean Sun's: its bore
    /// just clear of that tube, its wall inside the Moon phase cylinder's spacer.
    @Test(arguments: [false, true])
    func lunarDayHubRidesOnItsTube(_ dragonHand: Bool) {
        let hub = FrontDialLayout.lunarDayHub(dragonHand: dragonHand)
        let tube = FrontGearLayout.tubeRadius(dragonHand ? .nodes : .meanSun)
        #expect(hub.lowerBound > tube && hub.lowerBound - tube < 0.2)
        // The spacer's inside comes nearest the axis on the side away from its center (step 50).
        #expect(hub.upperBound < FrontDialLayout.moonSpacerRadii.lowerBound - FrontDialLayout.moonSpacerCenterOut)
    }

    /// b0 and the Dragon Hand each sit on the end of a central tube with a hole for what passes up
    /// through it (step 19b): b0's round the central arbor, the Dragon Hand's round the mean Sun's
    /// tube, each just clear of it and inside its own tube's bore; and nothing of either mesh lies
    /// inside its hole. The Dragon Hand's disc is wider than the nodes' tube, so it stands on it.
    @Test func b0AndTheDragonHandHaveHolesForWhatPassesThrough() {
        let b0Bore = FrontDial.b0Bore, hub = FrontDialLayout.dragonHub
        #expect(b0Bore > BackLayout.centralArborRadius && b0Bore <= FrontGearLayout.tubeBore(.meanSun) + 1e-9)
        #expect(hub.lowerBound > FrontGearLayout.tubeRadius(.meanSun))
        #expect(hub.lowerBound <= FrontGearLayout.tubeBore(.nodes) + 1e-9)
        #expect(hub.upperBound > FrontGearLayout.tubeRadius(.nodes))
        func innermost(_ mesh: Mesh) -> Double {
            Double(mesh.positions.map { simd_length(SIMD2($0.x, $0.y)) }.min()!)
        }
        let b0 = GearShape.mesh(for: FrontGearing.gear("b0").spec, spokes: nil, bore: b0Bore)
        #expect(innermost(b0) > b0Bore - 1e-4)
        #expect(innermost(PointerShape.dragonHandMesh()) > hub.lowerBound - 1e-4)
    }

    /// The Moon's parts reach no lower than `moonReach` below the disc's inside face: the
    /// cylinder's rim, b0, q1 and the sphere; the rim is the lowest, with b0 inside it, as Wright
    /// found the rim's height suits [W2006 p.328] (with the arbor behind the disc, in that face;
    /// the rod on the front carries them higher). The cylinder ends inside Mercury's ring, which reaches in to it.
    @Test func moonReachCoversEveryPartBelowTheAxle() {
        let b0 = FrontGearing.gear("b0").spec
        #expect(FrontDial.moonReach == FrontDialLayout.moonCylinderRimHeight)
        #expect(FrontDialLayout.b0BelowAxle + b0.thickness / 2 < FrontDial.moonReach)
        #expect(FrontGearing.q1.tipRadius < FrontDial.moonReach)
        #expect(FrontDialLayout.moonSphereDiameter / 2 < FrontDial.moonReach)
        let mercury = FrontDial.ringEdges("mercury").lowerBound - FrontDialLayout.moonCylinderRadius
        #expect(mercury > 0 && mercury < 0.2, "Mercury's ring \(mercury) mm from the cylinder")
    }

    /// The spacer on the cylinder's back "separated it from the next output" [F2021-SI §5.5.2]: it
    /// stands past the rim to a hair above whatever turns just below the cylinder (the Dragon
    /// Hand by default), never into it; and round the axis it is clear of everything inside it
    /// (b0, the optional pointers' hubs, q1) with the cheeks in its opening.
    @Test(arguments: [(false, false), (true, false), (false, true), (true, true)])
    func spacerRunsAHairAboveThePartBelow(_ fitted: (lunarDay: Bool, dragonHand: Bool)) {
        let layers = Self.layers(lunarDay: fitted.lunarDay, dragonHand: fitted.dragonHand)
        let below = layers[layers.count - 2].front
        let lifts = FrontDial.lifts(lunarDay: fitted.lunarDay, dragonHand: fitted.dragonHand)
        let bottom = FrontDial.cylinderBack + lifts.moon - FrontDialLayout.moonSpacerHeight
        #expect(bottom - below > 0.01 && bottom - below < 0.05, "the spacer \(bottom - below) mm above \(layers[layers.count - 2].name)")
        let radii = FrontDialLayout.moonSpacerRadii, gap = FrontDial.gap, out = FrontDialLayout.moonSpacerCenterOut
        // About its own center, `out` towards the sphere (step 50): nearest the axis on the far side.
        #expect(radii.lowerBound - out - FrontGearing.gear("b0").spec.tipRadius >= gap)
        // The Dragon Hand's disc reaches past the spacer, which stands on it, and stays under
        // the cylinder, which hides it from the front (step 42).
        // The spacer's farthest point from the axis is at its opening's edge on the outer circle.
        let open = FrontDialLayout.moonSpacerOpening / 2 * .pi / 180
        let farthest = (radii.upperBound * radii.upperBound + out * out + 2 * radii.upperBound * out * cos(open)).squareRoot()
        #expect(FrontDialLayout.dragonHub.upperBound - farthest >= 1)
        #expect(FrontDialLayout.dragonHub.upperBound < FrontDialLayout.moonCylinderRadius - FrontDialLayout.moonCylinderWall)
        let opening = FrontDialLayout.q1Opening
        // q1's hole's farthest corner from the spacer's center, inside its inner circle.
        let q1Corner = [opening.along.lowerBound, opening.along.upperBound].map {
            (opening.halfWidth * opening.halfWidth + ($0 - out) * ($0 - out)).squareRoot()
        }.max()!
        #expect(radii.lowerBound - q1Corner >= gap, "q1's hole inside the spacer")
        // The cheeks cross the spacer's circle inside its opening: where they meet its inner
        // circle, they stand inside the opening's edge.
        let cheek = FrontDialLayout.moonCheekGap / 2 + FrontDialLayout.moonCheekThickness
        let openHalf = FrontDialLayout.moonSpacerOpening / 2 * .pi / 180
        let along = (radii.lowerBound * radii.lowerBound - cheek * cheek).squareRoot()
        #expect(radii.lowerBound * sin(openHalf) - cheek >= gap && along * tan(openHalf) - cheek >= gap)
        #expect(radii.upperBound + out < FrontDialLayout.moonCylinderRadius - FrontDialLayout.moonCylinderWall)
    }

    /// b0 sits inside the Moon phase cylinder, meshing q1, and clears the parts on the central axis below
    /// it, the lunar-day pointer's hub and the Dragon Hand's disc, with either fitted.
    @Test(arguments: [(false, false), (true, false), (false, true), (true, true)])
    func b0ClearsTheHubsBelowIt(_ fitted: (lunarDay: Bool, dragonHand: Bool)) {
        let lifts = FrontDial.lifts(lunarDay: fitted.lunarDay, dragonHand: fitted.dragonHand)
        // The lower b0, with the arbor behind the disc.
        let b0Bottom = FrontDial.b0Middle(.arborBehind) + lifts.moon - FrontGearing.gear("b0").spec.thickness / 2
        // At the center, under the optional hubs, only the rings and the central tubes: the Date
        // and Sun pointers start out at their rings.
        var below = FrontDial.displayFront
        if fitted.lunarDay { below = FrontDial.lunarDayMiddle + FrontDialLayout.lunarDayPointer.thickness / 2 }
        if fitted.dragonHand { below = FrontDial.dragonMiddle + lifts.dragonHand + FrontDialLayout.dragonHand.thickness / 2 }
        #expect(b0Bottom - below > FrontDial.gap - 1e-9, "b0 \(b0Bottom - below) mm above the hub below it")
        // b0's top stays under the cylinder's disc: a gap under it at its highest, with the rod
        // on the front.
        for cylinder in FrontDial.cylinders {
            let b0Top = FrontDial.b0Middle(cylinder) + lifts.moon + FrontGearing.gear("b0").spec.thickness / 2
            #expect(FrontDial.cylinderBack + lifts.moon - b0Top > FrontDial.gap - 1e-9, "\(cylinder)")
        }
    }

    /// The rod across the cylinder's front (step 41): clear of the disc's face, its middle through
    /// the sphere's, the sphere resting on the face (no more than 0.45 mm into it: 0.2 until step
    /// 50 thickened the disc, recommended, owner OK'd, 2026-12-12) and wholly on the drum, the
    /// rod inside q1's teeth, b0 the front's gap under the disc. With the arbor behind the disc
    /// it lies `phaseArborSunk` into its groove.
    @Test func rodOnTheFrontClearsTheFaceAndCarriesTheSphereOnIt() {
        typealias L = FrontDialLayout
        let aboveFace = L.phaseAxleRise(.rodOnFront) - L.moonCylinderDiscThickness
        #expect(aboveFace - L.phaseRodRadius > FrontDial.gap)
        let sunk = L.moonSphereDiameter / 2 - aboveFace
        #expect(sunk >= 0 && sunk < 0.45, "the sphere \(sunk) mm into the face")
        #expect(L.moonSphereRadiusOut + L.moonSphereDiameter / 2 < L.moonCylinderRadius)
        #expect(L.phaseRodRadius < L.moonSphereDiameter / 2 && L.phaseRodRadius < FrontGearing.q1.rootRadius)
        #expect(L.b0UnderDisc == FrontDial.gap)
        #expect(L.phaseAxleRise(.arborBehind) == L.phaseArborSunk && L.phaseArborSunk > 0)
    }
    /// Each display ring is held (step 28): its faces flush with the others', its hub on the end of
    /// its own tube (the hub's hole inside the tube, clear of the tube passing through it to the
    /// rings inside), its arms behind every ring inside it and clear of the next ring's arms by
    /// `armGap`, the deepest clear of the sub-plate behind the Dial Plate; each tube, shorter than
    /// the one inside it, ends at its ring's arms, so behind the arms of the rings inside it.
    @Test func eachRingIsHeldByItsTubeAndClearsTheOnesInside() {
        let order = FrontDial.displayOrder
        for (ring, inside) in zip(order, order.dropFirst()) {
            #expect(FrontDial.ringMiddle(inside) == FrontDial.ringMiddle(ring), "\(inside)'s face flush with \(ring)'s")
            #expect(FrontDial.tubeRadius(ofRing: inside) < FrontDial.tubeRadius(ofRing: ring), "\(inside)'s tube inside \(ring)'s")
            #expect(FrontDial.ringEdges(inside).upperBound < FrontDial.ringEdges(ring).lowerBound, "a gap between \(inside) and \(ring)")
            // The outer ring's arms behind the inner ring's arms, and behind the inner ring itself.
            let armsFront = FrontDial.armMiddle(ring) + FrontDial.armLayerThickness(ring) / 2
            let insideArmsBack = FrontDial.armMiddle(inside) - FrontDial.armLayerThickness(inside) / 2
            let insideBack = FrontDial.ringMiddle(inside) - FrontDial.ringThickness / 2
            #expect(insideArmsBack - armsFront >= FrontDial.armGap - 1e-9, "\(ring)'s arms behind \(inside)'s")
            #expect(insideBack - armsFront >= FrontDial.armGap - 1e-9, "\(ring)'s arms behind \(inside)'s ring")
        }
        for ring in order {
            let hub = FrontDial.hub(ring)
            #expect(hub.lowerBound < FrontDial.tubeRadius(ofRing: ring), "\(ring)'s hub reaches its tube")
            #expect(hub.lowerBound - FrontDial.passingThrough(ring: ring) > 0.05, "\(ring)'s hub clears what passes through it")
            #expect(hub.upperBound < FrontDial.ringEdges(ring).lowerBound, "\(ring)'s hub inside the ring")
        }
        // The Date pointer's riser stands wholly on the Date ring, under the pointer.
        let riser = FrontDialLayout.datePointer.width / 2, edges = FrontDial.ringEdges("date")
        #expect(FrontDial.dateRiserOut - riser >= edges.lowerBound && FrontDial.dateRiserOut + riser <= edges.upperBound)
        #expect(FrontDial.dateRiserOut > FrontDialLayout.datePointer.from, "its middle under the pointer")
        let deepest = FrontDial.armMiddle(order[0]) - FrontDial.armLayerThickness(order[0]) / 2
        #expect(deepest - CircularPlateLayout.subPlateSpan.upperBound >= FrontDial.armGap - 1e-9, "the Date ring's arms clear the sub-plate")
    }

    /// The Sun's pointer stands on a post on its ring, which rises through the layers between
    /// the Sun's ring and the pointer. Nothing turning at those depths reaches the post's radius:
    /// the rings inside the Sun's end inside it, the planets' stones keep to their own rings,
    /// and the Date pointer starts out on the Date ring (step 8e).
    @Test func sunPostStandsWhereNothingElseReaches() {
        let out = FrontDialLayout.sunSphereRadiusOut, half = FrontDialLayout.sunPointer.width / 2
        let post = (out - half)...(out + half)
        #expect(FrontLayout.ring("venus").outerRadius < post.lowerBound)
        for planet in Planet.Name.allCases {
            let stoneOut = FrontDialLayout.stoneRadiusOut(planet), r = FrontDialLayout.stoneDiameter / 2
            #expect(!post.overlaps((stoneOut - r)...(stoneOut + r)), "\(planet)'s stone clear of the Sun's post")
        }
        #expect(FrontDialLayout.datePointer.from > post.upperBound)
        // The central pointers that do reach it pass over the golden sphere, which stands on the post.
        #expect(FrontDial.lunarDayMiddle > FrontDial.sunSphereTop && FrontDial.dragonMiddle > FrontDial.sunSphereTop)
    }
    /// The Earth's dome (step 26c; a half sphere on a collar since step 40) stands on the Moon
    /// phase cylinder's face over q1, which comes up through the disc: the shell's inside a gap
    /// over every point of q1 and round the whole of q1's hole; its post, on the arbor's squared
    /// end, clear of q1's teeth; the dome short of the phase sphere and, with the arbor behind
    /// the disc, of its hole; in both of the cylinder's arrangements. Its height under the
    /// Front Cover is `CoverClearanceTests`'.
    @Test(arguments: FrontDial.cylinders)
    func earthDomeClearsThePhaseGearingItCovers(_ cylinder: ReconstructionOptions.MoonCylinder) {
        let gap = FrontDial.gap, collar = FrontDialLayout.earthDomeCollar
        let a = FrontDialLayout.earthDomeRadius, h = FrontDialLayout.earthDomeHeight
        // The rim stands this far above the arbor, which lies in the disc's inside face or, as
        // the rod on the front, above it.
        let rim = FrontDialLayout.moonCylinderDiscThickness + collar - FrontDialLayout.phaseAxleRise(cylinder)
        // The shell's inside: a sphere through the rim and the crown, the shell's thickness smaller.
        let sphere = (a * a + h * h) / (2 * h), center = h - sphere, inner = sphere - FrontDialLayout.earthDomeShell
        func insideHeight(at reach: Double) -> Double { center + (inner * inner - reach * reach).squareRoot() }
        let q1 = FrontGearing.q1
        let along = (FrontDialLayout.q1Out - q1.thickness / 2 - 2 * q1.module)...(FrontDialLayout.q1Out + q1.thickness / 2)
        for i in 0...40 {
            let x = q1.tipRadius * (Double(i) / 20 - 1)
            let top = (q1.tipRadius * q1.tipRadius - x * x).squareRoot() - rim  // above the dome's rim
            for y in [along.lowerBound, along.upperBound] {
                let reach = (x * x + y * y).squareRoot()
                #expect(insideHeight(at: reach) - top >= gap, "q1 at (\(x), \(y)) \(insideHeight(at: reach) - top) mm under the dome")
            }
        }
        #expect(along.lowerBound - FrontDialLayout.earthDomePostRadius >= gap, "the post beside q1's teeth")
        let opening = FrontDialLayout.q1Opening
        let corner = (opening.halfWidth * opening.halfWidth + opening.along.upperBound * opening.along.upperBound).squareRoot()
        #expect(a - FrontDialLayout.earthDomeShell - corner >= gap, "the collar round q1's hole")
        let width = cylinder == .arborBehind ? FrontDialLayout.moonSphereHoleDiameter : FrontDialLayout.moonSphereDiameter
        let holeNear = FrontDialLayout.moonSphereRadiusOut - width / 2
        #expect(holeNear - a >= gap, "the dome short of the phase sphere and its hole")
        #expect(FrontDial.arborProud < collar, "the arbor's end under the dome")
    }
}
