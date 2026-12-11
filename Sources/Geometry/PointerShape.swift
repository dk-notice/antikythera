import Foundation
import Mechanism

/// The dials' pointers, in their own frame: lying in x, y, pointing along +y (12 o'clock
/// unturned, seen from the front), centered on z = 0 front to back, +z towards the front.
public enum PointerShape {
    /// A spiral pointer: a bar ending at the origin, where its follower pin stands and pokes
    /// `pinLength` forward into the slot. It is placed with the origin on the follower and slides
    /// through its hub as the pin moves from turn to turn [ASCE2014 §2.1].
    public static func spiralMesh(size: BackDialLayout.PointerSize, pinWidth: Double, pinLength: Double) -> Mesh {
        var mesh = bar(from: -size.length, to: 0, width: size.width, thickness: size.thickness)
        let pin = Extrusion.mesh(of: Outline(outer: Outline.rectangle(minX: -pinWidth / 2, maxX: pinWidth / 2,
                                                                      minY: -pinWidth / 2, maxY: pinWidth / 2)),
                                 thickness: pinLength)
        mesh.append(pin.moved(byZ: Float(pinLength / 2)))
        return mesh
    }

    /// A small dial's pointer: a bar from `tail` behind its axis to its length, on a round hub.
    public static func smallMesh(size: BackDialLayout.PointerSize, tail: Double, hubRadius: Double) -> Mesh {
        var mesh = bar(from: -tail, to: size.length, width: size.width, thickness: size.thickness)
        mesh.append(hubDisc(radius: hubRadius, thickness: size.thickness))
        return mesh
    }

    /// A front pointer (`FrontDialLayout.Pointer`): a bar out from the center, pointed at its tip;
    /// with a round hub at the center if `hubRadius` is given.
    public static func frontMesh(_ pointer: FrontDialLayout.Pointer, hubRadius: Double? = nil) -> Mesh {
        var mesh = bar(from: pointer.from, to: pointer.to, width: pointer.width, thickness: pointer.thickness)
        if let hubRadius {
            mesh.append(hubDisc(radius: hubRadius, thickness: pointer.thickness))
        }
        return mesh
    }

    /// The lunar-day pointer (`FrontDialLayout.lunarDayPointer`): a ring for a hub, riding on the
    /// tube that passes through it (`FrontDialLayout.lunarDayHub`), and a bar from it outwards.
    public static func lunarDayMesh(hub: ClosedRange<Double>) -> Mesh {
        let pointer = FrontDialLayout.lunarDayPointer
        var mesh = bar(from: hub.lowerBound, to: pointer.to, width: pointer.width, thickness: pointer.thickness)
        mesh.append(ring(hub, at: 0, thickness: pointer.thickness))
        return mesh
    }

    /// The Moon pointer (`FrontDialLayout.moonPointer`) with the phase device's openings: a plate
    /// for a hub with the opening q1 turns in (`q1Opening`, `moonHub`), the bar from it out to a
    /// ring round the phase sphere (`moonSphereRing`), and the bar on beyond to its point.
    public static func moonMesh() -> Mesh {
        let pointer = FrontDialLayout.moonPointer, hub = FrontDialLayout.moonHub, opening = FrontDialLayout.q1Opening
        let sphereRing = FrontDialLayout.moonSphereRing, out = FrontDialLayout.moonSphereRadiusOut
        // The bars end inside the ring's wall, at its middle, so they meet it with no gap.
        let wall = (sphereRing.lowerBound + sphereRing.upperBound) / 2
        let plate = Outline.rectangle(minX: -hub.halfWidth, maxX: hub.halfWidth, minY: hub.along.lowerBound, maxY: hub.along.upperBound)
        let hole = Outline.rectangle(minX: -opening.halfWidth, maxX: opening.halfWidth,
                                     minY: opening.along.lowerBound, maxY: opening.along.upperBound)
        var mesh = Extrusion.mesh(of: Outline(outer: plate, holes: [Array(hole.reversed())]), thickness: pointer.thickness)
        let w = pointer.width / 2
        mesh.append(Extrusion.mesh(of: Outline(outer: Outline.rectangle(minX: -w, maxX: w, minY: hub.along.upperBound - 0.1, maxY: out - wall)),
                                   thickness: pointer.thickness))
        mesh.append(ring(sphereRing, at: out, thickness: pointer.thickness))
        mesh.append(bar(from: out + wall, to: pointer.to, width: pointer.width, thickness: pointer.thickness))
        return mesh
    }

    /// The Moon's central disc (`FrontDialLayout.moonDiscRadius`), centered on z = 0, with the
    /// opening q1 turns in and a round hole for the phase sphere, as the pointer's own.
    public static func moonDiscMesh() -> Mesh {
        let opening = FrontDialLayout.q1Opening, out = FrontDialLayout.moonSphereRadiusOut
        let step = GearShape.maxArcStep * 4
        let q1Hole = Outline.rectangle(minX: -opening.halfWidth, maxX: opening.halfWidth,
                                       minY: opening.along.lowerBound, maxY: opening.along.upperBound)
        let sphereHole = Outline.circle(radius: FrontDialLayout.moonSphereRing.lowerBound, maxStep: step).map { $0 + SIMD2(0, out) }
        // A hole runs clockwise, the outer boundary counterclockwise (`Outline`).
        return Extrusion.mesh(of: Outline(outer: Outline.circle(radius: FrontDialLayout.moonDiscRadius, maxStep: step),
                                          holes: [Array(q1Hole.reversed()), Array(sphereHole.reversed())]),
                              thickness: FrontDialLayout.moonDiscThickness)
    }

    /// A round hub at the center: a solid disc.
    static func hubDisc(radius: Double, thickness: Double) -> Mesh {
        Extrusion.mesh(of: Outline(outer: Outline.circle(radius: radius, maxStep: GearShape.maxArcStep * 4)), thickness: thickness)
    }

    /// A flat ring centered `out` along y.
    static func ring(_ radii: ClosedRange<Double>, at out: Double, thickness: Double) -> Mesh {
        let step = GearShape.maxArcStep * 4
        func circle(_ r: Double) -> [SIMD2<Double>] { Outline.circle(radius: r, maxStep: step).map { $0 + SIMD2(0, out) } }
        // A hole runs clockwise, the outer boundary counterclockwise (`Outline`).
        return Extrusion.mesh(of: Outline(outer: circle(radii.upperBound), holes: [Array(circle(radii.lowerBound).reversed())]),
                              thickness: thickness)
    }

    /// The Dragon Hand (`FrontDialLayout.dragonHand`): the Head (the ascending node) along +y
    /// ending in a broad arrowhead, the Tail along −y ending in a fork, joined by a ring for a hub
    /// (`FrontDialLayout.dragonHub`) that the central tubes pass up through. Each end starts in the
    /// ring's wall, at its middle, so it meets the ring with no gap.
    public static func dragonHandMesh() -> Mesh {
        let hand = FrontDialLayout.dragonHand, hub = FrontDialLayout.dragonHub
        let w = hand.width / 2, reach = hand.to, wall = (hub.lowerBound + hub.upperBound) / 2
        let head = FrontDialLayout.dragonHeadWidth / 2, headStart = reach - FrontDialLayout.dragonHeadLength
        let fork = FrontDialLayout.dragonTailFork
        // Counterclockwise: the Head from the ring out to its point; the Tail from its left prong
        // (the fork's notch is the dip between the prongs) back to the ring.
        let headOutline: [SIMD2<Double>] = [[-w, wall], [w, wall], [w, headStart], [head, headStart], [0, reach],
                                            [-head, headStart], [-w, headStart]]
        let tailOutline: [SIMD2<Double>] = [[-w, -reach], [0, -(reach - fork)], [w, -reach], [w, -wall], [-w, -wall]]
        var mesh = Extrusion.mesh(of: Outline(outer: headOutline), thickness: hand.thickness)
        mesh.append(Extrusion.mesh(of: Outline(outer: tailOutline), thickness: hand.thickness))
        mesh.append(ring(hub, at: 0, thickness: hand.thickness))
        return mesh
    }

    /// A bar along y from `from` to `to`, its far end pointed so it reads as a pointer.
    static func bar(from: Double, to: Double, width: Double, thickness: Double) -> Mesh {
        let w = width / 2, point = min(width, (to - from) / 4)
        let outer: [SIMD2<Double>] = [[-w, from], [w, from], [w, to - point], [0, to], [-w, to - point]]
        return Extrusion.mesh(of: Outline(outer: outer), thickness: thickness)
    }
}
