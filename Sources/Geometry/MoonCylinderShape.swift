#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif
import Mechanism

/// The Moon phase cylinder of Fragment C (`FrontDialLayout`, "The Moon phase cylinder") in its
/// own frame: the Moon pointer's radius along +y, z = 0 on the disc's inside (back) face, +z
/// towards the front. So the disc lies from 0 to its thickness and everything else, the rim, the
/// cheeks and the spacer, stands on the inside face towards −z.
public enum MoonCylinderShape {
    typealias L = FrontDialLayout
    static let step = GearShape.maxArcStep * 4

    /// The cylinder: the disc with its three holes (the squared one at the center, the
    /// rectangular one q1 turns in, the round one the sphere sits in, touching the rim), the rim
    /// round its edge, and between the two outer holes the two cheeks with their cross-pin and
    /// the piece it holds down on the sphere's arbor [W2006 p.326].
    ///
    /// With the rod on the front (`ReconstructionOptions.MoonCylinder`), as the 2021 pictures
    /// draw the drum [F2021 Figs. 6f, 7], the face is plain round the dome: no round hole and no
    /// cheeks, only the two holes the dome covers.
    public static func mesh(_ cylinder: ReconstructionOptions.MoonCylinder) -> Mesh {
        let opening = L.q1Opening
        let square = squaredHole(half: L.moonCylinderSquareHole / 2)
        let q1Hole = Outline.rectangle(minX: -opening.halfWidth, maxX: opening.halfWidth,
                                       minY: opening.along.lowerBound, maxY: opening.along.upperBound)
        let sphereHole = Outline.circle(radius: L.moonSphereHoleDiameter / 2, maxStep: step).map { $0 + SIMD2(0, L.moonSphereRadiusOut) }
        // A hole runs clockwise, the outer boundary counterclockwise (`Outline`).
        let disc = Outline(outer: Outline.circle(radius: L.moonCylinderRadius, maxStep: step),
                           holes: [Array(square.reversed()), Array(q1Hole.reversed())]
                               + (cylinder == .arborBehind ? [Array(sphereHole.reversed())] : []))
        var mesh = Extrusion.mesh(of: disc, thickness: L.moonCylinderDiscThickness).moved(byZ: Float(L.moonCylinderDiscThickness / 2))
        mesh.append(RingShape.mesh(inner: L.moonCylinderRadius - L.moonCylinderWall, outer: L.moonCylinderRadius,
                                   thickness: L.moonCylinderRimHeight).moved(byZ: Float(-L.moonCylinderRimHeight / 2)))
        guard cylinder == .arborBehind else { return mesh }
        // The cheeks either side of the arbor, each ending in its taller holder; the piece
        // between the holders over the arbor; and the pin across all three [CDC2016 §1].
        let inner = L.moonCheekGap / 2, outer = inner + L.moonCheekThickness, holderInner = inner + L.moonHolderNarrower
        for side in [-1.0, 1.0] {
            func across(_ a: Double, _ b: Double) -> ClosedRange<Double> { min(side * a, side * b)...max(side * a, side * b) }
            mesh.append(box(x: across(inner, outer), y: L.moonCheeksAlong, z: -L.moonCheekHeight...0))
            mesh.append(box(x: across(holderInner, outer), y: L.moonHoldersAlong, z: -L.moonHolderHeight...0))
        }
        let arborTop = L.phaseArborSunk - L.phaseAxleRadius
        mesh.append(box(x: -holderInner...holderInner, y: L.moonHoldersAlong,
                        z: -L.moonHolderHeight...(arborTop - 0.1)))  // chosen: 0.1 mm clear of the arbor (step 40)
        let pinAt = SIMD3<Float>(0, Float(L.moonCheekPinAlong), Float(-L.moonCheekPinDepth))
        mesh.append(ShaftShape.crosswise(radius: L.moonCheekPinRadius, length: 2 * outer + 1).moved(by: pinAt))  // chosen: 0.5 mm proud each side (step 40)
        return mesh
    }

    /// The lost spacer on the cylinder's back: a part-circle about a point `moonSpacerCenterOut`
    /// out along +y, open towards the sphere's arbor (+y), standing `moonSpacerHeight` from the
    /// inside face.
    public static func spacer() -> Mesh {
        let radii = L.moonSpacerRadii, open = L.moonSpacerOpening / 2 * .pi / 180, center = SIMD2(0, L.moonSpacerCenterOut)
        // Counterclockwise from just past +y round to just short of it, along the outside, then
        // back along the inside.
        let from = Double.pi / 2 + open, to = Double.pi / 2 + 2 * .pi - open
        let count = max(8, Int(((to - from) * radii.upperBound / step).rounded(.up)))
        func arc(_ r: Double) -> [SIMD2<Double>] {
            (0...count).map { i in
                let a = from + (to - from) * Double(i) / Double(count)
                return center + SIMD2(r * cos(a), r * sin(a))
            }
        }
        let outline = Outline(outer: arc(radii.upperBound) + arc(radii.lowerBound).reversed())
        return Extrusion.mesh(of: outline, thickness: L.moonSpacerHeight).moved(byZ: Float(-L.moonSpacerHeight / 2))
    }

    /// The central arbor's squared end, through the disc's squared hole [W2006 p.328], centered on
    /// z = 0: a hair narrower than the hole, so its sides don't share the hole's faces, and
    /// turned with it.
    public static func squaredEnd(length: Double) -> Mesh {
        Extrusion.mesh(of: Outline(outer: squaredHole(half: L.moonCylinderSquareHole / 2 - 0.01)), thickness: length)
    }

    /// A square of side 2 × `half` about the center, counterclockwise, turned
    /// `moonCylinderSquareHoleTurn` clockwise seen from the front.
    static func squaredHole(half: Double) -> [SIMD2<Double>] {
        let a = -L.moonCylinderSquareHoleTurn * .pi / 180, c = cos(a), s = sin(a)
        return Outline.rectangle(minX: -half, maxX: half, minY: -half, maxY: half).map { SIMD2(c * $0.x - s * $0.y, s * $0.x + c * $0.y) }
    }

    static func box(x: ClosedRange<Double>, y: ClosedRange<Double>, z: ClosedRange<Double>) -> Mesh {
        Extrusion.mesh(of: Outline(outer: Outline.rectangle(minX: x.lowerBound, maxX: x.upperBound, minY: y.lowerBound, maxY: y.upperBound)),
                       thickness: z.upperBound - z.lowerBound)
            .moved(byZ: Float((z.lowerBound + z.upperBound) / 2))
    }
}
