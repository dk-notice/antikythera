#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif
import Mechanism

/// Flat rings about the origin, centered on z = 0: the front dial's turning rings (`held`) and its
/// calendar ring, the zodiac's band of the Dial Plate, and the sink's floor drilled with its holes.
public enum RingShape {
    public static func mesh(inner: Double, outer: Double, thickness: Double) -> Mesh {
        let holes = inner > 0 ? [Outline.hole(radius: inner, maxStep: GearShape.maxArcStep)] : []
        return Extrusion.mesh(of: Outline(outer: Outline.circle(radius: outer, maxStep: GearShape.maxArcStep), holes: holes),
                              thickness: thickness)
    }

    /// A square bar with a round hole along it, its sides along x and y: the fixed tube's
    /// squared end (step 46).
    public static func square(side: Double, inner: Double, thickness: Double) -> Mesh {
        let half = side / 2
        return Extrusion.mesh(of: Outline(outer: Outline.rectangle(minX: -half, maxX: half, minY: -half, maxY: half),
                                          holes: [Outline.hole(radius: inner, maxStep: GearShape.maxArcStep)]),
                              thickness: thickness)
    }

    /// An open ring held from behind by arms on a hub (step 28): the ring centered on z = 0, the
    /// hub round its tube and the arms `armDrop` behind the ring's middle, `armThickness` thick,
    /// running straight out from the hub. With no drop, the arms lie in the ring's own layer and
    /// end at its inside edge; with a drop, each ends under the ring's middle in a square post up
    /// to the ring's back, so the arms pass behind any ring inside this one. Arm `k` stands
    /// `360 k / arms` degrees clockwise from 12 seen from the front. Every piece is a closed slab;
    /// pieces touch or overlap.
    public static func held(inner: Double, outer: Double, thickness: Double, hub: ClosedRange<Double>, arms: Int,
                            armWidth: Double, armThickness: Double, armDrop: Double) -> Mesh {
        var mesh = Self.mesh(inner: inner, outer: outer, thickness: thickness)
        let layer = armDrop == 0 ? thickness : armThickness
        mesh.append(Self.mesh(inner: hub.lowerBound, outer: hub.upperBound, thickness: layer).moved(byZ: Float(-armDrop)))
        let middle = (inner + outer) / 2, half = armWidth / 2
        // Into the hub's rim by half of it, so the arm is joined however the hub's circle is cut.
        let from = (hub.lowerBound + hub.upperBound) / 2
        let to = armDrop == 0 ? inner : middle + half
        for k in 0..<arms {
            let degrees = 360 * Double(k) / Double(arms)
            func bar(_ along: ClosedRange<Double>) -> Outline {
                let a = degrees * .pi / 180
                let out = SIMD2(sin(a), cos(a)), side = SIMD2(cos(a), -sin(a))  // clockwise from 12; side to its right
                // Counterclockwise, as `Outline` needs (traced clockwise the arm was inside-out and
                // lit pale until 2026-12-13): inner right, outer right, outer left, inner left.
                return Outline(outer: [out * along.lowerBound + side * half, out * along.upperBound + side * half,
                                       out * along.upperBound - side * half, out * along.lowerBound - side * half])
            }
            mesh.append(Extrusion.mesh(of: bar(from...to), thickness: layer).moved(byZ: Float(-armDrop)))
            if armDrop > 0 {
                let postBottom = -armDrop + armThickness / 2, postTop = -thickness / 2
                mesh.append(Extrusion.mesh(of: bar((middle - half)...(middle + half)), thickness: postTop - postBottom)
                    .moved(byZ: Float((postBottom + postTop) / 2)))
            }
        }
        return mesh
    }

    /// A ring drilled with round holes all on one circle, evenly spaced (`centers`, degrees
    /// clockwise from 12 seen from the front). Built as one sector per hole, each from halfway to
    /// the hole before to halfway to the next, since one outline with hundreds of holes would be
    /// slow to fill with triangles.
    /// `only`, if given, keeps just the pieces round those holes (indices into `holeDegrees`), so
    /// the floor can be drawn in two parts (step 27f).
    public static func drilled(inner: Double, outer: Double, thickness: Double, holeCircle: Double,
                               holeDegrees: [Double], holeDiameter: Double, only: Set<Int>? = nil) -> Mesh {
        var mesh = Mesh()
        let half = 180.0 / Double(holeDegrees.count)
        let arcSteps = 3
        func point(_ r: Double, _ degrees: Double) -> SIMD2<Double> {
            let a = degrees * .pi / 180
            return SIMD2(r * sin(a), r * cos(a))
        }
        for (k, center) in holeDegrees.enumerated() where only?.contains(k) ?? true {
            // Clockwise in degrees is counterclockwise in the outline's frame reversed: walk the
            // outer arc from the clockwise end back, then the inner arc forward, for a
            // counterclockwise loop.
            let outerArc = (0...arcSteps).map { point(outer, center + half - 2 * half * Double($0) / Double(arcSteps)) }
            let innerArc = (0...arcSteps).map { point(inner, center - half + 2 * half * Double($0) / Double(arcSteps)) }
            let c = point(holeCircle, center)
            let hole = Outline.hole(radius: holeDiameter / 2, maxStep: 2 * .pi / 12).map { c + $0 }
            mesh.append(Extrusion.mesh(of: Outline(outer: outerArc + innerArc, holes: [hole]), thickness: thickness))
        }
        return mesh
    }
}
