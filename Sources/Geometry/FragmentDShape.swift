import Foundation
import Mechanism
import simd

/// Fragment D's parts as solids (`FragmentD`, step 36): the arbor, stepped from square to round
/// and finished in a dome; its cross pin; the three rivets; and the disk and the gear r1, each
/// with the square hole the arbor's end fills. The arbor, the pin and the rivets are built at
/// their depths (z in millimeters from b1's middle), on r1's axis, so they are placed at z = 0
/// and turned with r1; the disk and the gear are centered on z = 0, as every gear is.
public enum FragmentDShape {
    static let arcStep = 2 * Double.pi / 48

    /// The arbor: square through the disk and half the gear, round and no wider for the rest of
    /// the gear, its full round section from the gear's front through the D-plate, and the dome.
    public static func arbor() -> Mesh {
        let round = Outline.circle(radius: FragmentD.roundDiameter / 2, maxStep: arcStep)
        var mesh = slab(Outline(outer: square()), FragmentD.squareSpan)
        mesh.append(slab(Outline(outer: Outline.circle(radius: FragmentD.squareSide / 2, maxStep: arcStep)), FragmentD.neckSpan))
        mesh.append(slab(Outline(outer: round), FragmentD.roundSpan))
        mesh.append(dome(rim: round, height: FragmentD.domeHeight).moved(byZ: Float(FragmentD.roundSpan.upperBound)))
        return mesh
    }

    /// The cross pin, lying along x through the arbor's end. The arbor is drawn whole: its
    /// cross hole is where the pin passes through it.
    public static func pin() -> Mesh {
        ShaftShape.crosswise(radius: FragmentD.pinDiameter / 2, length: FragmentD.pinLength).moved(byZ: Float(FragmentD.pinMiddle))
    }

    /// The three rivets through the disk and the gear, as one mesh.
    public static func rivets() -> Mesh {
        let span = FragmentD.rivetSpan
        let rivet = ShaftShape.mesh(radius: FragmentD.rivetDiameter / 2, length: span.upperBound - span.lowerBound)
        var mesh = Mesh()
        for p in FragmentD.rivets {
            mesh.append(rivet.moved(by: SIMD3(Float(p.x), Float(p.y), Float((span.lowerBound + span.upperBound) / 2))))
        }
        return mesh
    }

    /// Venus's disk, with its square hole.
    public static func disk(radius: Double, thickness: Double) -> Mesh {
        Extrusion.mesh(of: Outline(outer: Outline.circle(radius: radius, maxStep: GearShape.maxArcStep), holes: [squareHole()]),
                       thickness: thickness)
    }

    /// r1's face: a solid gear with the square hole (`GearShape.outline`, for its label too).
    public static func gearOutline(_ gear: GearSpec) -> Outline {
        var outline = GearShape.outline(for: gear, spokes: nil)
        outline.holes.append(squareHole())
        return outline
    }

    public static func gear(_ gear: GearSpec) -> Mesh {
        Extrusion.mesh(of: gearOutline(gear), thickness: gear.thickness)
    }

    // MARK: Pieces

    static func square() -> [SIMD2<Double>] {
        let half = FragmentD.squareSide / 2
        return Outline.rectangle(minX: -half, maxX: half, minY: -half, maxY: half)
    }

    static func squareHole() -> [SIMD2<Double>] { Array(square().reversed()) }

    /// An outline pushed out between two depths.
    static func slab(_ outline: Outline, _ span: ClosedRange<Double>) -> Mesh {
        Extrusion.mesh(of: outline, thickness: span.upperBound - span.lowerBound)
            .moved(byZ: Float((span.lowerBound + span.upperBound) / 2))
    }

    /// A shallow dome standing on z = 0 over a round `rim` (counterclockwise, about the origin):
    /// the cap of a sphere, `height` high at its middle, closed underneath.
    static func dome(rim: [SIMD2<Double>], height: Double) -> Mesh {
        let a = simd_length(rim[0])
        let sphere = (a * a + height * height) / (2 * height)  // the sphere's radius
        let edge = asin(a / sphere)                            // the rim's angle from the top
        let rings = 4
        var mesh = Mesh()
        // Rings from the rim up, then the top; each point's normal is its direction from the
        // sphere's center, which is below the rim.
        var ringStarts: [UInt32] = []
        for i in 0..<rings {
            let angle = edge * (1 - Double(i) / Double(rings))
            ringStarts.append(UInt32(mesh.positions.count))
            for p in rim {
                let out = p / a
                let normal = SIMD3(Float(out.x * sin(angle)), Float(out.y * sin(angle)), Float(cos(angle)))
                _ = mesh.addVertex(SIMD3(Float(out.x * sphere * sin(angle)), Float(out.y * sphere * sin(angle)),
                                         Float(sphere * cos(angle) - (sphere - height))), normal: normal)
            }
        }
        let top = mesh.addVertex(SIMD3(0, 0, Float(height)), normal: [0, 0, 1])
        let n = UInt32(rim.count)
        for i in 0..<rings {
            for j in 0..<n {
                let lowerA = ringStarts[i] + j, lowerB = ringStarts[i] + (j + 1) % n
                if i + 1 < rings {
                    let upperA = ringStarts[i + 1] + j, upperB = ringStarts[i + 1] + (j + 1) % n
                    mesh.addTriangle(lowerA, lowerB, upperB)
                    mesh.addTriangle(lowerA, upperB, upperA)
                } else {
                    mesh.addTriangle(lowerA, lowerB, top)
                }
            }
        }
        // Underneath: a fan facing down.
        let center = mesh.addVertex(SIMD3(0, 0, 0), normal: [0, 0, -1])
        let under = rim.map { mesh.addVertex(SIMD3(Float($0.x), Float($0.y), 0), normal: [0, 0, -1]) }
        for j in 0..<rim.count {
            mesh.addTriangle(center, under[(j + 1) % rim.count], under[j])
        }
        return mesh
    }
}
