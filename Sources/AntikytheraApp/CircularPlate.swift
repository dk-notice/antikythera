import Geometry
import Mechanism
import Renderer
import simd

/// The Circular Plate and what it carries apart from gears, placed for a moment: the plate on the
/// long pillars (shown or hidden with the plates, `Plate.circular`); the fixed sub-plate behind
/// the Front Plate; the 52's and the true Sun's arbors through the plate, the crank and pin on the
/// true Sun's arbor and the follower that tracks the pin; the true Sun's and the Date's tubes up
/// to their rings. The gears in front of the plate are drawn with the rest of the front gearing
/// (`FrontGearTrains`). Where each part is comes from Mechanism (`CircularPlateLayout`,
/// `FrontGearAngles`); this only draws them. Built in step 7d (docs/features/circular-plate.md).
///
/// All pale bronze, as hypothetical: no part of the plate or its gearing survives, only the long
/// pillars it sat on (CLAUDE.md, "Code style for this project").
@MainActor
struct CircularPlate {
    private struct Part {
        let mesh: MeshHandle
        let z: Double
    }

    private let plate: Part, subPlate: Part
    private let arbors: [(position: PlanePoint, part: Part)]
    private let crank: Part, pin: Part, arm: Part, hub: Part
    /// The true Sun's tube, from its follower to the Sun's ring, and the Date tube, from the
    /// plate's front to the Date ring.
    private let tubes: [Part]

    init(renderer: FrameRenderer) throws {
        let layout = CircularPlateLayout.self
        plate = Part(mesh: try renderer.upload(RingShape.mesh(inner: layout.boreRadius, outer: FrontLayout.circularPlateRadius,
                                                              thickness: FrontLayout.circularPlateThickness)),
                     z: layout.plateMiddle)
        let sub = layout.subPlateSpan
        subPlate = Part(mesh: try renderer.upload(RingShape.mesh(inner: layout.boreRadius, outer: layout.subPlateRadius,
                                                                 thickness: sub.upperBound - sub.lowerBound)),
                        z: (sub.lowerBound + sub.upperBound) / 2)
        arbors = try layout.arbors.map { arbor in
            (arbor.position, Part(mesh: try renderer.upload(ShaftShape.mesh(radius: FrontGearLayout.arborRadius,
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
        tubes = try [(CircularPlateLayout.Tube.trueSun, "sun"), (.date, "date")].map { tube, ring in
            let start = layout.tubeStart(tube), end = FrontDial.discMiddle(ring)
            return Part(mesh: try renderer.upload(ShaftShape.mesh(radius: layout.tubeRadius(tube), length: end - start)),
                        z: (start + end) / 2)
        }
    }

    func items(at moment: Moment, showsPlate: Bool) -> [DrawItem] {
        let b1 = MainDrive.angle(at: moment)
        func item(_ part: Part, at p: PlanePoint = PlanePoint(x: 0, y: 0), turnedBy angle: Double = 0) -> DrawItem {
            DrawItem(mesh: part.mesh, transform: MechanismScene.placed(SIMD3(Float(p.x), Float(p.y), Float(part.z)), turnedBy: angle),
                     material: .paleBronze)
        }
        var items = [item(subPlate)]
        if showsPlate { items.append(item(plate, turnedBy: b1)) }
        items += arbors.map { item($0.part, at: $0.position.turned(b1 * 180 / .pi)) }
        items.append(item(crank, at: FrontGearAngles.center(of: "true sun 56", at: moment)))
        items.append(item(pin, at: FrontGearAngles.trueSunPin(at: moment)))
        let follower = FrontGearAngles.trueSunFollower(at: moment) * .pi / 180
        items += [item(arm, turnedBy: follower), item(hub, turnedBy: follower)]
        items += tubes.map { item($0, turnedBy: b1) }
        return items
    }
}
