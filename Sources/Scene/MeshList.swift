import Geometry

/// Every mesh the scene draws, numbered in the order it was built: a `MeshHandle` is a place in
/// this list (step 72). The scene builds its meshes here with no GPU; a renderer copies the list
/// to its GPU, catching up on what was added since its last frame (the Mac's
/// `FrameRenderer.renderFrame`; the web version's from step 75), so a handle names the same mesh
/// on either side. Meshes are only ever added: lettering and labels are built the first time
/// they are shown, long after the rest.
///
/// Holding the meshes here, not only on the GPU, lets the design manifest, the exploded view and
/// the labels measure them with no GPU at all.
public final class MeshList {
    private var meshes: [Mesh] = []
    private var boxes: [(min: SIMD3<Float>, max: SIMD3<Float>)] = []
    private var reaches: [Float] = []

    public init() {}

    public enum Problem: Error, CustomStringConvertible {
        case malformed(String)

        public var description: String {
            switch self {
            case .malformed(let why): "mesh refused: \(why)"
            }
        }
    }

    /// Adds a mesh and returns its handle. Refuses one that would draw wrongly with no error, as
    /// the renderer's upload did before step 72: a vertex without its normal, an index past the last vertex, a
    /// stray index that makes no whole triangle, or no triangle at all.
    public func add(_ mesh: Mesh) throws -> MeshHandle {
        guard mesh.positions.count == mesh.normals.count else {
            throw Problem.malformed("\(mesh.positions.count) positions but \(mesh.normals.count) normals")
        }
        guard !mesh.indices.isEmpty, mesh.indices.count % 3 == 0,
              mesh.indices.allSatisfy({ Int($0) < mesh.positions.count }) else {
            throw Problem.malformed("its indices don't make whole triangles of its \(mesh.positions.count) vertices")
        }
        meshes.append(mesh)
        boxes.append(mesh.positions.dropFirst().reduce((mesh.positions[0], mesh.positions[0])) {
            (pointwiseMin($0.0, $1), pointwiseMax($0.1, $1))
        })
        reaches.append(mesh.positions.reduce(0) { Swift.max($0, length(SIMD2($1.x, $1.y))) })
        return MeshHandle(index: meshes.count - 1)
    }

    /// How many meshes there are: the handles run from 0 to one less.
    public var count: Int { meshes.count }

    /// Every handle, in order.
    public var handles: [MeshHandle] { meshes.indices.map { MeshHandle(index: $0) } }

    public subscript(handle: MeshHandle) -> Mesh { meshes[handle.index] }

    /// The smallest box round a mesh, in its own frame (millimeters): the exploded view
    /// (step 19a) works out from it how deep each part is.
    public func bounds(of handle: MeshHandle) -> (min: SIMD3<Float>, max: SIMD3<Float>) {
        boxes[handle.index]
    }

    /// How far a mesh reaches from its own z axis (millimeters): the circle a part sweeps as it
    /// turns about that axis, which its box overstates at the corners (step 44, the check of
    /// the turning parts against the case).
    public func reach(of handle: MeshHandle) -> Float {
        reaches[handle.index]
    }
}
