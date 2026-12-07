import Foundation
import simd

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
                    normals: dome.normals.map { simd_normalize(SIMD3($0.x, $0.y, $0.z / squash)) },
                    indices: dome.indices)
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
