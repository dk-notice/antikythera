#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Round shapes for the front dial's "little spheres": a whole sphere (the true Sun's golden one),
/// and a closed half sphere, two of which make the Moon's half-silver, half-dark phase sphere.
/// Centered on the origin, smooth-shaded.
public enum SphereShape {
    /// Rings of latitude from pole to pole, and points round each ring (chosen: smooth at the
    /// sizes the window shows).
    static let latitudeSteps = 24, longitudeSteps = 48

    public static func mesh(radius: Double) -> Mesh {
        cap(radius: radius, fromPolar: 0, toPolar: .pi)
    }

    /// The half sphere on +z: its dome, and a flat disc closing it at z = 0, facing −z.
    public static func hemisphere(radius: Double) -> Mesh {
        var mesh = cap(radius: radius, fromPolar: 0, toPolar: .pi / 2)
        let disc = Outline.circle(radius: radius, maxStep: 2 * .pi / Double(longitudeSteps))
        let center = mesh.addVertex([0, 0, 0], normal: [0, 0, -1])
        let rim = disc.map { mesh.addVertex(SIMD3(Float($0.x), Float($0.y), 0), normal: [0, 0, -1]) }
        for i in rim.indices {
            mesh.addTriangle(center, rim[(i + 1) % rim.count], rim[i])
        }
        return mesh
    }

    /// A planet's stone, cut as a cabochon: a dome `diameter` across and `height` high on +z,
    /// closed by a flat base at z = 0 facing −z. A half sphere squashed along z; its normals
    /// follow the squashed surface (scaled by the inverse, as normals transform).
    public static func cabochon(diameter: Double, height: Double) -> Mesh {
        let radius = diameter / 2, squash = Float(height / radius)
        let dome = hemisphere(radius: radius)
        return Mesh(positions: dome.positions.map { SIMD3($0.x, $0.y, $0.z * squash) },
                    normals: dome.normals.map { normalize(SIMD3($0.x, $0.y, $0.z / squash)) },
                    indices: dome.indices)
    }

    /// A hollow dome: a shell `shell` thick cut from a sphere, `radius` across its open rim at
    /// z = 0 and `height` high at its crown, closed by the flat ring of its rim facing −z; and a
    /// post `postRadius` round up the middle from `postBase` (at or below the rim) to just inside the
    /// crown, which holds it. Two closed pieces, the post's top inside the shell's material.
    public static func dome(radius: Double, height: Double, shell: Double, postRadius: Double, postBase: Double = 0,
                            collar: Double = 0) -> Mesh {
        let sphere = (radius * radius + height * height) / (2 * height)  // through the rim and the crown
        let center = height - sphere                                     // the sphere's center, below the rim
        let inner = sphere - shell
        let outerPolar = acos(-center / sphere), innerPolar = acos(-center / inner)
        var mesh = cap(radius: sphere, fromPolar: 0, toPolar: outerPolar).moved(byZ: Float(center))
        // The inside, facing in: the same cap, smaller, wound the other way.
        let inside = cap(radius: inner, fromPolar: 0, toPolar: innerPolar).moved(byZ: Float(center))
        mesh.append(Mesh(positions: inside.positions, normals: inside.normals.map { -$0 },
                         indices: stride(from: 0, to: inside.indices.count, by: 3).flatMap {
                             [inside.indices[$0], inside.indices[$0 + 2], inside.indices[$0 + 1]] }))
        // The rim: the flat ring between the two caps' lower edges, facing −z. Its points are the
        // caps' own lowest rows, so the shell closes.
        let innerRim = inner * sin(innerPolar)
        let rim = (0..<longitudeSteps).map { k -> (UInt32, UInt32) in
            let around = 2 * Double.pi * Double(k) / Double(longitudeSteps)
            let o = mesh.addVertex(SIMD3(Float(radius * cos(around)), Float(radius * sin(around)), 0), normal: [0, 0, -1])
            let i = mesh.addVertex(SIMD3(Float(innerRim * cos(around)), Float(innerRim * sin(around)), 0), normal: [0, 0, -1])
            return (o, i)
        }
        for k in 0..<longitudeSteps {
            let (o0, i0) = rim[k], (o1, i1) = rim[(k + 1) % longitudeSteps]
            // Seen from below (−z) counterclockwise: outer, inner, then the next.
            mesh.addTriangle(o0, i0, o1)
            mesh.addTriangle(i0, i1, o1)
        }
        // The post, up to its top's edge on the inside of the crown, plus half the shell, so its
        // top lies in the shell's material.
        let top = center + (inner * inner - postRadius * postRadius).squareRoot() + shell / 2
        mesh.append(ShaftShape.mesh(radius: postRadius, length: top - postBase).moved(byZ: Float((top + postBase) / 2)))
        // The collar under the rim: a ring as thick as the shell, from the rim down.
        if collar > 0 {
            mesh.append(RingShape.mesh(inner: radius - shell, outer: radius, thickness: collar).moved(byZ: Float(-collar / 2)))
        }
        return mesh
    }

    /// The sphere's surface between two polar angles from +z, facing out.
    static func cap(radius: Double, fromPolar start: Double, toPolar end: Double) -> Mesh {
        var mesh = Mesh()
        let rows = max(1, Int((Double(latitudeSteps) * (end - start) / .pi).rounded()))
        var grid: [[UInt32]] = []
        for row in 0...rows {
            let polar = start + (end - start) * Double(row) / Double(rows)
            grid.append((0..<longitudeSteps).map { k in
                let around = 2 * Double.pi * Double(k) / Double(longitudeSteps)
                let n = SIMD3(sin(polar) * cos(around), sin(polar) * sin(around), cos(polar))
                return mesh.addVertex(SIMD3<Float>(n * radius), normal: SIMD3<Float>(n))
            })
        }
        for row in 0..<rows {
            for k in 0..<longitudeSteps {
                let a = grid[row][k], b = grid[row][(k + 1) % longitudeSteps]
                let c = grid[row + 1][k], d = grid[row + 1][(k + 1) % longitudeSteps]
                // Rows run from the +z pole down: counterclockwise seen from outside is a, c, d.
                // At a pole one of the two triangles has no area: left out.
                if !(row == rows - 1 && end == .pi) { mesh.addTriangle(a, c, d) }
                if !(row == 0 && start == 0) { mesh.addTriangle(a, d, b) }
            }
        }
        return mesh
    }
}
