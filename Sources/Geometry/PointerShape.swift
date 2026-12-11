import Foundation
import Mechanism
import simd

/// The dials' pointers, in their own frame: lying in x, y, pointing along +y (12 o'clock
/// unturned, seen from the front), centered on z = 0 front to back, +z towards the front.
public enum PointerShape {
    /// A spiral pointer [ASCE2014 §2.1, Figs. 3, 5] (`SpiralPointerFixing`): the bar, standing off
    /// the plate at the height of its bracket's upper holes, which it slides through as the pin
    /// moves from turn to turn; at its outer end the tip, turned down to the plate; under the tip
    /// the guiding pin, poking `pinDepth` into the slot; and through the tip the arrow-shaped pin,
    /// pointing outwards just above the plate. In the frame of `SpiralPointerFixingShape`: the
    /// origin is the guiding pin's place on the plate's back face, heights from the plate are −z.
    public static func spiralMesh(size: BackDialLayout.PointerSize, pinWidth: Double, pinDepth: Double) -> Mesh {
        typealias Fixing = SpiralPointerFixing
        let w = size.width / 2, tip = Fixing.tipLength / 2
        var mesh = SpiralPointerFixingShape.slab(Outline(outer: Outline.rectangle(minX: -w, maxX: w, minY: -size.length, maxY: tip)),
                                                 Fixing.pointer)
        mesh.append(SpiralPointerFixingShape.slab(Outline(outer: Outline.rectangle(minX: -w, maxX: w, minY: -tip, maxY: tip)),
                                                  Fixing.standOff...Fixing.pointer.lowerBound))
        mesh.append(SpiralPointerFixingShape.slab(Outline(outer: SpiralPointerFixingShape.square(pinWidth)), -pinDepth...Fixing.standOff))
        mesh.append(arrowPin(from: tip))
        return mesh
    }

    /// The arrow-shaped pin: a cylinder along +y from the tip's outer face, ending in a cone.
    static func arrowPin(from start: Double) -> Mesh {
        typealias Fixing = SpiralPointerFixing
        let r = Float(Fixing.arrowPinRadius), z = -Float(Fixing.arrowPinHeight), steps = 16
        let y0 = Float(start), y1 = Float(start + Fixing.arrowPinReach - Fixing.arrowPinCone), y2 = Float(start + Fixing.arrowPinReach)
        func around(_ i: Int) -> SIMD3<Float> {
            let angle = 2 * Float.pi * Float(i % steps) / Float(steps)
            return SIMD3(cos(angle), 0, sin(angle))
        }
        var mesh = Mesh()
        let back = mesh.addVertex(SIMD3(0, y0, z), normal: [0, -1, 0])
        // The cone's surface leans forward by its half angle.
        let lean = simd_normalize(SIMD2(Float(Fixing.arrowPinCone), r))
        for i in 0..<steps {
            let a = around(i), b = around(i + 1)
            func point(_ d: SIMD3<Float>, _ y: Float) -> SIMD3<Float> { SIMD3(r * d.x, y, z + r * d.z) }
            // The flat end against the tip.
            let e0 = mesh.addVertex(point(a, y0), normal: [0, -1, 0]), e1 = mesh.addVertex(point(b, y0), normal: [0, -1, 0])
            mesh.addTriangle(back, e0, e1)
            // The cylinder's wall.
            let a0 = mesh.addVertex(point(a, y0), normal: a), b0 = mesh.addVertex(point(b, y0), normal: b)
            let a1 = mesh.addVertex(point(a, y1), normal: a), b1 = mesh.addVertex(point(b, y1), normal: b)
            mesh.addTriangle(a0, b1, b0)
            mesh.addTriangle(a0, a1, b1)
            // The cone, to its point.
            let middle = simd_normalize(a + b)
            let c0 = mesh.addVertex(point(a, y1), normal: SIMD3(lean.x * a.x, lean.y, lean.x * a.z))
            let c1 = mesh.addVertex(point(b, y1), normal: SIMD3(lean.x * b.x, lean.y, lean.x * b.z))
            let apex = mesh.addVertex(SIMD3(0, y2, z), normal: SIMD3(lean.x * middle.x, lean.y, lean.x * middle.z))
            mesh.addTriangle(c0, apex, c1)
        }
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
