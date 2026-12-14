import Geometry
import Mechanism
import Scene
import Renderer
import simd

/// The Circular Plate and what it carries apart from gears, placed for a moment: the plate on the
/// long pillars (shown or hidden with the plates, `Plate.circular`); the fixed sub-plate behind
/// the Front Plate, held by a bar riveted to the Front Plate's back (step 8e); the arbors, studs and hubs through and behind the plate; the crank and pin on
/// the true Sun's arbor and the follower that tracks the pin; the superior planets' pins; the
/// output tubes up to their rings. The gears are drawn with the rest of the front gearing
/// (`FrontGearTrains`). Where each part is comes from Mechanism (`CircularPlateLayout`,
/// `FrontGearAngles`); this only draws them. Built in steps 7d and 7e
/// (docs/features/circular-plate.md).
///
/// All pale bronze: no part of the plate or its gearing survives, only the long pillars it sat on
/// (CLAUDE.md, "Code style for this project"). All hypothetical (`Evidence.Part.frontGearing`)
/// but the plate itself, inferred from the long pillars, and the Date tube on it, which carries the
/// Date ring: reconstructed (`Evidence.Part.circularPlate`, `.dateTube`).
@MainActor
struct CircularPlate {
    private struct Part {
        let mesh: MeshHandle
        let z: Double
    }

    private let plate: Part, subPlate: Part, subPlateBar: Part
    /// A rivet's head, a low dome facing back, and the depth of its flat face: on the bar's back
    /// and on the fixed 56's back face.
    private let rivetHead: MeshHandle
    private let barRivetZ: Double, fixed56RivetZ: Double
    private let arbors: [(name: String, position: PlanePoint, part: Part)]
    private let crank: Part, pin: Part, arm: Part, hub: Part
    /// Mars's, Jupiter's and Saturn's pins, each from its pin gear's face through its slot.
    private let superiorPins: [(planet: Planet.Name, part: Part)]
    /// Each output tube, from its follower or output gear (the Date tube from the plate's front) to
    /// its ring.
    private let tubes: [(tube: CircularPlateLayout.Tube, part: Part)]
    /// The pin across the end of each superior planet's stud (`CircularPlateLayout.studPinMiddle`).
    private let studPins: [(planet: Planet.Name, part: Part)]

    init(renderer: FrameRenderer) throws {
        let layout = CircularPlateLayout.self
        plate = Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontLayout.circularPlateHole, outer: FrontLayout.circularPlateRadius,
                                                              thickness: FrontLayout.circularPlateThickness)),
                     z: layout.plateMiddle)
        let sub = layout.subPlateSpan
        subPlate = Part(mesh: try renderer.upload(RingShape.mesh(inner: layout.boreRadius, outer: layout.subPlateRadius,
                                                                 thickness: sub.upperBound - sub.lowerBound)),
                        z: (sub.lowerBound + sub.upperBound) / 2)
        let barSpan = layout.subPlateBarSpan, reach = layout.subPlateBarReach
        subPlateBar = Part(mesh: try renderer.upload(PlateShape.mesh(minX: -layout.subPlateBarWidth / 2, maxX: layout.subPlateBarWidth / 2,
                                                                     minY: reach.lowerBound, maxY: reach.upperBound,
                                                                     thickness: barSpan.upperBound - barSpan.lowerBound)),
                           z: (barSpan.lowerBound + barSpan.upperBound) / 2)
        rivetHead = try renderer.upload(SphereShape.cabochon(diameter: layout.rivetHeadDiameter, height: layout.rivetHeadHeight))
        barRivetZ = barSpan.lowerBound
        fixed56RivetZ = layout.fixed56Back
        arbors = try layout.arbors.map { arbor in
            (Connections.arbor(arbor.name), arbor.position, Part(mesh: try renderer.upload(ShaftShape.mesh(radius: layout.radius(of: arbor),
                                                                            length: arbor.span.upperBound - arbor.span.lowerBound)),
                                  z: (arbor.span.lowerBound + arbor.span.upperBound) / 2))
        }
        let crankMiddle = layout.layerMiddle(layout.crankLayer), followerMiddle = layout.layerMiddle(layout.followerLayer)
        crank = Part(mesh: try renderer.upload(RingShape.mesh(inner: FrontGearLayout.arborRadius, outer: layout.crankRadius,
                                                              thickness: layout.crankThickness)),
                     z: crankMiddle)
        // The pin reaches from the crank's back face to the follower's.
        let from = followerMiddle - layout.followerThickness / 2, to = crankMiddle - layout.crankThickness / 2
        pin = Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontGearLayout.pinRadius, length: to - from)), z: (from + to) / 2)
        let follower = layout.follower
        arm = Part(mesh: try renderer.upload(FollowerShape.arm(follower, thickness: layout.followerThickness)), z: followerMiddle)
        hub = Part(mesh: try renderer.upload(FollowerShape.hub(follower, tubeRadius: layout.tubeRadius(.trueSun),
                                                               thickness: layout.followerThickness)),
                   z: followerMiddle)
        superiorPins = try FrontGearing.superiorPlanets.map { planet in
            let span = layout.pinSpan(planet)
            return (planet, Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontGearLayout.pinRadius, length: span.upperBound - span.lowerBound)),
                                 z: (span.lowerBound + span.upperBound) / 2))
        }
        // The pin across each stud's end, lying flat (step 46): drawn along y, turned to its direction.
        let studPin = try renderer.upload(ShaftShape.crosswise(radius: layout.studPinRadius, length: layout.studPinLength))
        studPins = FrontGearing.superiorPlanets.map { ($0, Part(mesh: studPin, z: layout.studPinMiddle($0))) }
        let rings: [CircularPlateLayout.Tube: String] = [.trueSun: "sun", .mars: "mars", .jupiter: "jupiter", .saturn: "saturn", .date: "date"]
        tubes = try CircularPlateLayout.Tube.allCases.map { tube in
            let ring = rings[tube]!
            let start = layout.tubeStart(tube), end = FrontDial.armMiddle(ring)
            return (tube, Part(mesh: try renderer.upload(RingShape.mesh(inner: layout.tubeBore(tube), outer: layout.tubeRadius(tube),
                                                                        thickness: end - start)),
                               z: (start + end) / 2))
        }
    }

    func items(at moment: Moment, showsPlate: Bool, options: ReconstructionOptions) -> [ScenePart] {
        let b1 = MainDrive.angle(at: moment)
        func item(_ part: Part, _ name: String, at p: PlanePoint = PlanePoint(x: 0, y: 0), turnedBy angle: Double = 0) -> ScenePart {
            ScenePart(DrawItem(mesh: part.mesh, transform: MechanismScene.placed(SIMD3(Float(p.x), Float(p.y), Float(part.z)), turnedBy: angle),
                               material: .paleBronze), name)
        }
        var items = [item(subPlate, "Sub-Plate"), item(subPlateBar, "Sub-Plate bar", turnedBy: CircularPlateLayout.subPlateBarDirection * .pi / 180)]
        // The rivets' heads face back: each dome turned over about x.
        let facingBack = simd_float4x4(simd_quatf(angle: .pi, axis: [1, 0, 0]))
        for (points, z, name) in [(CircularPlateLayout.subPlateBarRivets, barRivetZ, "Sub-Plate bar rivet"),
                                  (CircularPlateLayout.fixed56Rivets, fixed56RivetZ, "fixed gear 56 rivet")] {
            items += points.map {
                ScenePart(DrawItem(mesh: rivetHead, transform: MechanismScene.placed(SIMD3(Float($0.x), Float($0.y), Float(z)), turnedBy: 0) * facingBack,
                                   material: .paleBronze), name)
            }
        }
        if showsPlate { items.append(item(plate, "Circular Plate", turnedBy: b1)) }
        items += arbors.map { item($0.part, $0.name, at: $0.position.turned(b1 * 180 / .pi)) }
        items.append(item(crank, "true Sun pin arm", at: FrontGearAngles.center(of: "true Sun 56", at: moment)))
        items.append(item(pin, "true Sun pin", at: FrontGearAngles.trueSunPin(at: moment)))
        let follower = FrontGearAngles.trueSunFollower(at: moment) * .pi / 180
        items += [item(arm, "true Sun follower", turnedBy: follower), item(hub, "true Sun follower", turnedBy: follower).turned()]
        items += superiorPins.map {
            item($0.part, Connections.planetPart($0.planet, "pin"), at: FrontGearAngles.superiorPin($0.planet, at: moment, options: options))
        }
        items += studPins.map {
            item($0.part, Connections.planetPart($0.planet, "stud pin"), at: CircularPlateLayout.studAxis($0.planet).turned(b1 * 180 / .pi),
                 turnedBy: b1 + (CircularPlateLayout.studPinDirection($0.planet) - 90) * .pi / 180)  // the mesh lies along x, 3 o'clock
        }
        items += tubes.map { item($0.part, Connections.tube($0.tube), turnedBy: b1) }
        return items
    }
}
