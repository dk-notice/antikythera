import simd

/// A triangle mesh, ready to hand to the renderer: one position and one normal per vertex, three
/// indices per triangle, counterclockwise seen from outside. Millimeters, in the part's own frame.
///
/// A vertex on a sharp edge appears once per face that meets there, each copy with that face's
/// normal; on a smooth curve the copies are shared. So "is it closed" is a question about
/// positions, not indices. Copied from Lepine.
public struct Mesh: Sendable {
    public var positions: [SIMD3<Float>] = []
    public var normals: [SIMD3<Float>] = []
    public var indices: [UInt32] = []

    public init() {}

    public init(positions: [SIMD3<Float>], normals: [SIMD3<Float>], indices: [UInt32]) {
        self.positions = positions
        self.normals = normals
        self.indices = indices
    }

    public var triangleCount: Int { indices.count / 3 }

    /// Adds a vertex and returns its index.
    mutating func addVertex(_ position: SIMD3<Float>, normal: SIMD3<Float>) -> UInt32 {
        positions.append(position)
        normals.append(normal)
        return UInt32(positions.count - 1)
    }

    mutating func addTriangle(_ a: UInt32, _ b: UInt32, _ c: UInt32) {
        indices += [a, b, c]
    }

    /// Adds another mesh's triangles alongside this one's, as one mesh.
    mutating func append(_ other: Mesh) {
        let offset = UInt32(positions.count)
        positions += other.positions
        normals += other.normals
        indices += other.indices.map { $0 + offset }
    }

    /// The box round its points.
    public var bounds: Box {
        positions.reduce(Box(min: SIMD3(repeating: .infinity), max: SIMD3(repeating: -.infinity))) {
            Box(min: simd_min($0.min, $1), max: simd_max($0.max, $1))
        }
    }

    /// The same mesh moved along z.
    func moved(byZ dz: Float) -> Mesh { moved(by: SIMD3(0, 0, dz)) }

    /// The same mesh moved by `offset`.
    func moved(by offset: SIMD3<Float>) -> Mesh {
        Mesh(positions: positions.map { $0 + offset }, normals: normals, indices: indices)
    }
}

extension Mesh {
    /// The edges that keep this mesh from being a closed, consistently wound shell, matched by
    /// position (a sharp edge's vertex is stored once per face). A closed mesh uses every edge
    /// exactly once each way; empty means closed.
    ///
    /// With `touchingShells`, closed shells that share an edge (the drilled calendar ring's
    /// wedges) pass too: each edge need only be used as often one way as the other. That is what
    /// the renderer's cutaway (step 19b) needs: where a part is cut, the inside of its far wall
    /// shows as the cut face, so the part must have no hole to see through.
    public func edgeProblems(touchingShells: Bool = false) -> [String] {
        var ids: [SIMD3<Int32>: Int] = [:]
        func id(_ index: UInt32) -> Int {
            let p = positions[Int(index)]
            let key = SIMD3<Int32>((p * 100_000).rounded(.toNearestOrEven))  // 10 nm grid
            if let existing = ids[key] { return existing }
            ids[key] = ids.count
            return ids.count - 1
        }
        var directed: [SIMD2<Int>: Int] = [:]
        for t in 0..<triangleCount {
            let c = (0..<3).map { id(indices[3 * t + $0]) }
            for k in 0..<3 { directed[SIMD2(c[k], c[(k + 1) % 3]), default: 0] += 1 }
        }
        var problems: [String] = []
        for (edge, count) in directed {
            let reverse = directed[SIMD2(edge.y, edge.x)] ?? 0
            if touchingShells ? count != reverse : count != 1 || reverse != 1 { problems.append("edge \(edge): \(count) one way, \(reverse) the other") }
        }
        return problems
    }

    /// The volume of each piece that is inside-out, its triangles facing in (an outline traced
    /// the wrong way round, as the display rings' arms were until 2026-12-13): it lights as if
    /// seen from behind. A piece is the triangles joined by shared corners, matched by position
    /// as in `edgeProblems`; each piece's volume comes by the divergence theorem, negative when
    /// it faces in. Empty means every piece faces out. Its limit: an inside-out piece with a
    /// corner exactly on a larger outward piece's corner joins it, and the larger one's volume
    /// hides it.
    public func insideOutPieces() -> [Double] {
        var piece: [Int] = []
        func root(_ i: Int) -> Int {
            var i = i
            while piece[i] != i { piece[i] = piece[piece[i]]; i = piece[i] }
            return i
        }
        var ids: [SIMD3<Int32>: Int] = [:]
        let corner = indices.map { index -> Int in
            let key = SIMD3<Int32>((positions[Int(index)] * 100_000).rounded(.toNearestOrEven))  // 10 nm grid
            if let existing = ids[key] { return existing }
            ids[key] = ids.count
            piece.append(ids.count - 1)
            return ids.count - 1
        }
        for t in 0..<triangleCount {
            let a = root(corner[3 * t])
            for k in 1..<3 { piece[root(corner[3 * t + k])] = a }
        }
        var volumes: [Int: Double] = [:]
        for t in 0..<triangleCount {
            let p = (0..<3).map { SIMD3<Double>(positions[Int(indices[3 * t + $0])]) }
            let cross = SIMD3(p[1].y * p[2].z - p[1].z * p[2].y, p[1].z * p[2].x - p[1].x * p[2].z,
                              p[1].x * p[2].y - p[1].y * p[2].x)
            volumes[root(corner[3 * t]), default: 0] += (p[0] * cross).sum() / 6
        }
        return volumes.values.filter { $0 < -1e-9 }.sorted()
    }
}

/// A box along the axes, from its least corner to its greatest: millimeters.
public struct Box: Sendable, Equatable {
    public var min: SIMD3<Float>
    public var max: SIMD3<Float>

    public init(min: SIMD3<Float>, max: SIMD3<Float>) {
        self.min = min
        self.max = max
    }
}
