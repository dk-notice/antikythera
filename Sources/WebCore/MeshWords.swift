import Geometry

/// A mesh as 32-bit words for JavaScript (step 73), ready to copy into GPU buffers as they are:
///
///     vertex count, index count,
///     positions (x y z per vertex, Float, millimeters, the mesh's own frame),
///     normals (x y z per vertex, Float),
///     indices (UInt32, three a triangle, wound counterclockwise seen from outside)
enum MeshWords {
    static func words(of mesh: Mesh) -> [UInt32] {
        var words: [UInt32] = [UInt32(mesh.positions.count), UInt32(mesh.indices.count)]
        words.reserveCapacity(2 + 6 * mesh.positions.count + mesh.indices.count)
        for p in mesh.positions { words += [p.x.bitPattern, p.y.bitPattern, p.z.bitPattern] }
        for n in mesh.normals { words += [n.x.bitPattern, n.y.bitPattern, n.z.bitPattern] }
        words += mesh.indices
        return words
    }
}
