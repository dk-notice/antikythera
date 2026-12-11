import Testing
@testable import AntikytheraApp
import Mechanism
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
        let sun = centered("sun pointer", FrontDial.sunMiddle, FrontDialLayout.sunPointer.thickness)
        let sphere = centered("little golden sphere", FrontDial.sunSphereMiddle, FrontDialLayout.sunSphereDiameter)
        var layers = [Layer(name: "stones", back: mercuryFace, front: mercuryFace + FrontDialLayout.stoneHeight),
                      centered("date pointer", FrontDial.dateMiddle, FrontDialLayout.datePointer.thickness),
                      Layer(name: "sun pointer and golden sphere", back: sun.back, front: sphere.front)]
        if lunarDay { layers.append(centered("lunar-day pointer", FrontDial.lunarDayMiddle, FrontDialLayout.lunarDayPointer.thickness)) }
        if dragonHand {
            layers.append(centered("dragon hand", FrontDial.dragonMiddle + lifts.dragonHand, FrontDialLayout.dragonHand.thickness))
        }
        // The Moon pointer and what hangs below it: b0, q1 and the phase sphere on its axle.
        let axle = FrontDial.phaseAxleMiddle + lifts.moon
        layers.append(Layer(name: "moon's parts", back: axle - FrontDial.moonReach,
                            front: axle + FrontDialLayout.moonSphereDiameter / 2))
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
    /// just clear of that tube, its wall inside the Moon pointer's hub.
    @Test(arguments: [false, true])
    func lunarDayHubRidesOnItsTube(_ dragonHand: Bool) {
        let hub = FrontDialLayout.lunarDayHub(dragonHand: dragonHand)
        let tube = FrontGearLayout.tubeRadius(dragonHand ? .nodes : .meanSun)
        #expect(hub.lowerBound > tube && hub.lowerBound - tube < 0.2)
        #expect(hub.upperBound < FrontDialLayout.moonHub.halfWidth)
    }

    /// b0 and the Dragon Hand each sit on the end of a central tube with a hole for what passes up
    /// through it (step 19b): b0's round the Moon's arbor, the Dragon Hand's round the mean Sun's
    /// tube, each just clear of it and inside its own tube's bore; and nothing of either mesh lies
    /// inside its hole. The Dragon Hand's hub is wider than the nodes' tube, so it stands on it.
    @Test func b0AndTheDragonHandHaveHolesForWhatPassesThrough() {
        let wall = 0.5  // the tubes' (`FrontGearLayout.Tube`)
        let b0Bore = FrontDial.b0Bore, hub = FrontDialLayout.dragonHub
        #expect(b0Bore > FrontDial.moonArborRadius && b0Bore <= FrontGearLayout.tubeRadius(.meanSun) - wall + 1e-9)
        #expect(hub.lowerBound > FrontGearLayout.tubeRadius(.meanSun))
        #expect(hub.lowerBound <= FrontGearLayout.tubeRadius(.nodes) - wall + 1e-9)
        #expect(hub.upperBound > FrontGearLayout.tubeRadius(.nodes))
        func innermost(_ mesh: Mesh) -> Double {
            Double(mesh.positions.map { simd_length(SIMD2($0.x, $0.y)) }.min()!)
        }
        let b0 = GearShape.mesh(for: FrontGearing.gear("b0").spec, spokes: nil, bore: b0Bore)
        #expect(innermost(b0) > b0Bore - 1e-4)
        #expect(innermost(PointerShape.dragonHandMesh()) > hub.lowerBound - 1e-4)
    }

    /// The Moon's parts reach no lower than `moonReach` below the axle: b0, q1, the sphere and the
    /// Moon's disc (step 28), which lies at the pointer's depth inside Mercury's ring.
    @Test func moonReachCoversEveryPartBelowTheAxle() {
        let discBack = FrontDialLayout.moonPointer.thickness / 2 + FrontDialLayout.moonDiscThickness / 2
        #expect(discBack <= FrontDial.moonReach)
        #expect(FrontDialLayout.moonDiscRadius < FrontDial.ringEdges("mercury").lowerBound)
        let b0 = FrontGearing.gear("b0").spec
        #expect(FrontDialLayout.b0BelowAxle + b0.thickness / 2 <= FrontDial.moonReach)
        #expect(FrontGearing.q1.tipRadius <= FrontDial.moonReach)
        #expect(FrontDialLayout.moonSphereDiameter / 2 <= FrontDial.moonReach)
    }

    /// b0 sits under the Moon pointer, meshing q1, and clears the parts on the central axis below
    /// it, the lunar-day pointer's hub and the Dragon Hand's, with either fitted.
    @Test(arguments: [(false, false), (true, false), (false, true), (true, true)])
    func b0ClearsTheHubsBelowIt(_ fitted: (lunarDay: Bool, dragonHand: Bool)) {
        let lifts = FrontDial.lifts(lunarDay: fitted.lunarDay, dragonHand: fitted.dragonHand)
        let b0Bottom = FrontDial.b0Middle + lifts.moon - FrontGearing.gear("b0").spec.thickness / 2
        // At the center, under the optional hubs, only the rings and the central tubes: the Date
        // and Sun pointers start out at their rings.
        var below = FrontDial.displayFront
        if fitted.lunarDay { below = FrontDial.lunarDayMiddle + FrontDialLayout.lunarDayPointer.thickness / 2 }
        if fitted.dragonHand { below = FrontDial.dragonMiddle + lifts.dragonHand + FrontDialLayout.dragonHand.thickness / 2 }
        #expect(b0Bottom - below > FrontDial.gap - 1e-9, "b0 \(b0Bottom - below) mm above the hub below it")
        // b0's top stays under the Moon pointer's hub.
        let b0Top = FrontDial.b0Middle + lifts.moon + FrontGearing.gear("b0").spec.thickness / 2
        #expect(b0Top < FrontDial.moonMiddle + lifts.moon - FrontDialLayout.moonPointer.thickness / 2)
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
    /// The Earth's dome (step 26c), in the Moon pointer's frame, its rim `earthDomeRimLift` above
    /// the pointer's front face: the rim a gap over the phase sphere's axle, which passes under it;
    /// the shell's inside a gap over every point of q1, which stands in the hub across the axle;
    /// its post clear of q1's teeth; the dome inside the phase sphere's reach. Its height under
    /// the Front Cover is `CoverClearanceTests`'.
    @Test func earthDomeClearsThePhaseGearingItCovers() {
        let gap = FrontDial.gap, lift = FrontDialLayout.earthDomeRimLift
        let a = FrontDialLayout.earthDomeRadius, h = FrontDialLayout.earthDomeHeight
        #expect(lift - FrontDialLayout.phaseAxleRadius >= gap - 1e-9, "the rim over the axle")
        // The shell's inside: a sphere through the rim and the crown, the shell's thickness smaller.
        let sphere = (a * a + h * h) / (2 * h), center = h - sphere, inner = sphere - FrontDialLayout.earthDomeShell
        func insideHeight(at reach: Double) -> Double { center + (inner * inner - reach * reach).squareRoot() }
        let q1 = FrontGearing.q1
        let along = (FrontDialLayout.q1Out - q1.thickness / 2 - 2 * q1.module)...(FrontDialLayout.q1Out + q1.thickness / 2)
        for i in 0...40 {
            let x = q1.tipRadius * (Double(i) / 20 - 1)
            let top = (q1.tipRadius * q1.tipRadius - x * x).squareRoot() - lift  // above the rim
            for y in [along.lowerBound, along.upperBound] {
                let reach = (x * x + y * y).squareRoot()
                #expect(insideHeight(at: reach) - top >= gap, "q1 at (\(x), \(y)) \(insideHeight(at: reach) - top) mm under the dome")
            }
        }
        #expect(along.lowerBound - FrontDialLayout.earthDomePostRadius >= gap, "the post beside q1's teeth")
        let sphereNear = FrontDialLayout.moonSphereRadiusOut - FrontDialLayout.moonSphereRing.upperBound
        #expect(sphereNear - a >= gap, "the dome reaches the phase sphere's ring")
    }
}
