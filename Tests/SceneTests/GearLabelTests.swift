import Foundation
import Testing
import Geometry
import Mechanism
@testable import Scene

/// Gear labels (step 20b): every gear labeled on each face that can carry one, the text from the
/// data, each label on its own gear's metal and inside no other part, and closed for the cutaway.
/// Carried with its gear into the Mac's frame: AppTests' `GearLabelTests`.
@MainActor @Suite struct GearLabelTests {
    static let later = ExplodedViewTests.later

    /// The gears too small for even their name, with the reason, so a change that loses a label
    /// shows here.
    static let unlabeled: Set<String> = []  // none since step 28 drew b0 at q1's measured size

    /// Every gear drawn carries its whole mark, on both faces (a crown gear on its back), but the
    /// few too small; a part that isn't a gear carries none.
    @Test func everyGearIsLabeledOnEachFace() throws {
        let scene = try SharedScene.get()
        let faces = scene.labels.allFaces
        #expect(Set(faces.map(\.spec.label)) == Set(GearLabel.gears.map(\.label)), "every gear, and only gears, has a face to label")
        for face in faces {
            let labels = GearLabels.labels(for: face)
            if Self.unlabeled.contains(face.spec.label) {
                #expect(labels.isEmpty, "\(face.spec.label) now fits a label: take it off the list")
                continue
            }
            #expect(labels.map(\.seenFromBack) == face.faces, "\(face.spec.label): \(labels.map(\.label.text))")
            // With the defaults every one fits the whole mark: a change that shortens one shows here.
            for (_, label) in labels {
                #expect(label.text == GearLabel.texts(for: face.spec)[0], "\(face.spec.label): \(label.text)")
            }
        }
        let parts = scene.labeled(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: .standard))
        let gears = Set(GearLabel.gears.map(\.label)).subtracting(Self.unlabeled)
        // The plates and brackets are labeled too (step 20c, `PartLabelTests`).
        let labeled = parts.filter { $0.label != nil && PartLabel.entry($0.name) == nil }.map(\.name)
        #expect(labeled.count == Set(labeled).count, "a gear labeled twice")
        #expect(Set(labeled) == Set(parts.map(\.name)).intersection(gears))
    }

    /// The full text where the rim allows: on the large gears, the whole mark at the largest size.
    @Test func largeGearsCarryTheWholeMark() throws {
        let scene = try SharedScene.get()
        for name in ["b1", "e3", "d2", "m1", "Mars output gear 80"] {
            let face = try #require(scene.labels.allFaces.first { $0.spec.label == name })
            for (_, label) in GearLabels.labels(for: face) {
                #expect(label.text == GearLabel.texts(for: face.spec)[0] && label.height == 1.0, "\(name): \(label.text) at \(label.height) mm")
            }
        }
    }

    /// Each label lies on its own gear and inside no other part, at two moments, so gears turning
    /// against each other are seen in two places: every point of its sunk underside is inside its
    /// gear's metal, and every point of its top, standing just proud of the face, is inside no
    /// other drawn part. With each set of options that changes which parts are drawn.
    @Test func everyLabelIsOnItsGearAndClearOfOthers() throws {
        let scene = try SharedScene.get()
        var problems: [String] = []
        // The defaults at two moments; each other set of options once, as it changes only which
        // parts are drawn.
        // The same moments and options the plates' labels are fitted against (`PartLabels`).
        let cases = [(PartLabels.moments[0], ReconstructionOptions.standard)]
            + PartLabels.optionSets.map { (PartLabels.moments[1], $0) }
        for (moment, options) in cases {
            let parts = scene.labeled(scene.parts(at: moment, plates: Set(Plate.allCases), options: options))
            let solids = parts.map { Solid(scene.meshes[$0.item.mesh], $0.item.transform) }
            for (index, part) in parts.enumerated() {
                guard let label = part.labelItem else { continue }
                let mesh = scene.meshes[label.mesh]
                // Each face's slab: its top stands 0.01 mm proud at the label's greatest depth
                // from the gear's middle; the rest is sunk into the gear.
                let top = mesh.positions.map { abs($0.z) }.max()!
                var off = 0, buried: Set<String> = []
                // Points every 0.25 mm along each edge, ends included, so a long stroke crossing
                // a hole's corner between its ends is seen. Neighboring triangles share edges:
                // each edge is sampled once.
                var points: [(position: SIMD3<Float>, world: SIMD3<Float>)] = []
                var edges: Set<UInt64> = []
                for t in stride(from: 0, to: mesh.indices.count, by: 3) {
                    let corners = (0..<3).map { mesh.indices[t + $0] }
                    for (i, j) in [(corners[0], corners[1]), (corners[1], corners[2]), (corners[2], corners[0])]
                    where edges.insert(UInt64(min(i, j)) << 32 | UInt64(max(i, j))).inserted {
                        let a = mesh.positions[Int(i)], b = mesh.positions[Int(j)]
                        let steps = max(1, Int((length(b - a) / 0.25).rounded(.up)))
                        for k in 0...steps {
                            let position = a + (b - a) * Float(k) / Float(steps)
                            let world = label.transform * SIMD4(position, 1)
                            points.append((position, SIMD3(world.x, world.y, world.z)))
                        }
                    }
                }
                // Only parts whose box meets the label's can hold one of its points.
                let low = points.reduce(SIMD3(repeating: .infinity)) { pointwiseMin($0, $1.world) }
                let high = points.reduce(SIMD3(repeating: -.infinity)) { pointwiseMax($0, $1.world) }
                let near = solids.indices.filter { $0 != index && all(solids[$0].low .<= high) && all(solids[$0].high .>= low) }
                for (position, p) in points {
                    // Below the gear's face (the top less what stands proud) it must be in the
                    // gear; at the top, in nothing else; the side walls between, neither.
                    let depth = abs(position.z)
                    if depth < top - 0.011 {
                        if !solids[index].contains(p), !solids[index].containsAlongTheSecondRay(p) { off += 1 }
                    } else if depth > top - 1e-4 {
                        for other in near where solids[other].containsConfirmed(p) {
                            buried.insert(parts[other].name)
                        }
                    }
                }
                if off > 0 { problems.append("\(part.name) at \(CalendarDate(moment)): \(off) points of its label off its metal") }
                if !buried.isEmpty { problems.append("\(part.name) at \(CalendarDate(moment)): its label inside \(buried.sorted())") }
            }
        }
        #expect(problems.isEmpty, "\(problems.count) problems:\n\(problems.joined(separator: "\n"))")
    }

    /// A drawn part's closed mesh in the world, for asking whether a point is inside it.
    struct Solid {
        let triangles: [(SIMD3<Float>, SIMD3<Float>, SIMD3<Float>)]
        let low: SIMD3<Float>, high: SIMD3<Float>
        /// The ray's fixed direction, in an odd direction so it never runs along an edge.
        static let direction = normalize(SIMD3<Float>(0.8017, 0.4423, 0.4019))
        /// Two directions across the ray: seen along the ray, a point is (dot u, dot v).
        static let across: (u: SIMD3<Float>, v: SIMD3<Float>) = {
            let u = normalize(cross(direction, [0, 0, 1]))
            return (u, cross(direction, u))
        }()
        /// The triangles sorted into a grid by their outline seen along the ray: a triangle whose
        /// outline misses a point can't be crossed by that point's ray, so only its cell's
        /// triangles are tested. A speed-up only: the same crossings are counted.
        let grid: [[Int]], gridLow: SIMD2<Float>, cell: SIMD2<Float>, cells: Int

        init(_ mesh: Mesh, _ transform: Transform) {
            let points = mesh.positions.map { p -> SIMD3<Float> in
                let w = transform * SIMD4(p, 1)
                return SIMD3(w.x, w.y, w.z)
            }
            triangles = stride(from: 0, to: mesh.indices.count, by: 3).map {
                (points[Int(mesh.indices[$0])], points[Int(mesh.indices[$0 + 1])], points[Int(mesh.indices[$0 + 2])])
            }
            low = points.reduce(SIMD3(repeating: .infinity)) { pointwiseMin($0, $1) }
            high = points.reduce(SIMD3(repeating: -.infinity)) { pointwiseMax($0, $1) }

            let flat = points.map(Self.seenAlongTheRay)
            let flatLow = flat.reduce(SIMD2(repeating: .infinity)) { pointwiseMin($0, $1) }
            let flatHigh = flat.reduce(SIMD2(repeating: -.infinity)) { pointwiseMax($0, $1) }
            cells = max(1, min(64, Int(Double(triangles.count).squareRoot())))
            gridLow = flatLow
            cell = pointwiseMax((flatHigh - flatLow) / Float(cells), SIMD2(repeating: 1e-6))
            var grid = [[Int]](repeating: [], count: cells * cells)
            for (index, (a, b, c)) in triangles.enumerated() {
                // Padded by 0.1 µm, so rounding at a triangle's edge never drops a crossing.
                let corners = [a, b, c].map(Self.seenAlongTheRay)
                let pad = SIMD2<Float>(repeating: 1e-4)
                let first = Self.index(of: corners.reduce(SIMD2(repeating: .infinity)) { pointwiseMin($0, $1) } - pad, gridLow, cell, cells)
                let last = Self.index(of: corners.reduce(SIMD2(repeating: -.infinity)) { pointwiseMax($0, $1) } + pad, gridLow, cell, cells)
                for x in first.x...last.x { for y in first.y...last.y { grid[y * cells + x].append(index) } }
            }
            self.grid = grid
        }

        static func seenAlongTheRay(_ p: SIMD3<Float>) -> SIMD2<Float> { SIMD2(dot(p, across.u), dot(p, across.v)) }

        static func index(of p: SIMD2<Float>, _ low: SIMD2<Float>, _ cell: SIMD2<Float>, _ cells: Int) -> (x: Int, y: Int) {
            let i = (p - low) / cell
            return (min(cells - 1, max(0, Int(i.x.rounded(.down)))), min(cells - 1, max(0, Int(i.y.rounded(.down)))))
        }

        /// Inside, by counting the crossings of a ray (Möller–Trumbore for each triangle the ray
        /// can reach).
        func contains(_ p: SIMD3<Float>) -> Bool {
            guard all(p .>= low), all(p .<= high) else { return false }
            let flat = Self.seenAlongTheRay(p)
            // The grid spans every triangle's outline, so a point off it crosses nothing; clamping
            // it to an edge cell only tests a few triangles that miss.
            let at = Self.index(of: flat, gridLow, cell, cells)
            return Self.crossings(from: p, along: Self.direction, grid[at.y * cells + at.x].lazy.map { triangles[$0] }) % 2 == 1
        }
        /// Inside along two rays. A ray that grazes an edge shared by two triangles can be counted
        /// once where it should be twice (step 40: one point of b0's label against the Moon phase
        /// cylinder's spacer, which it is nowhere near), so a point found inside another part is
        /// confirmed with a second ray in another direction, against every triangle: a point
        /// truly inside is inside along both. Used only for the few points the first ray finds
        /// inside another part, where testing every triangle costs nothing; the same for a point
        /// the first ray finds outside its own gear (`containsAlongTheSecondRay`).
        func containsConfirmed(_ p: SIMD3<Float>) -> Bool {
            contains(p) && Self.crossings(from: p, along: Self.secondDirection, triangles) % 2 == 1
        }
        /// Inside along the second ray alone: a point the first ray finds outside its own gear is
        /// off its metal only if this ray agrees, for the same grazing (step 69: one corner of
        /// f1's label, 12.2 mm from its center, well inside the metal).
        func containsAlongTheSecondRay(_ p: SIMD3<Float>) -> Bool {
            Self.crossings(from: p, along: Self.secondDirection, triangles) % 2 == 1
        }
        static let secondDirection = normalize(SIMD3<Float>(-0.3671, 0.6113, -0.7012))

        static func crossings(from p: SIMD3<Float>, along direction: SIMD3<Float>,
                              _ triangles: some Sequence<(SIMD3<Float>, SIMD3<Float>, SIMD3<Float>)>) -> Int {
            var crossings = 0
            for (a, b, c) in triangles {
                let e1 = b - a, e2 = c - a
                let h = cross(direction, e2)
                let det = dot(e1, h)
                if abs(det) < 1e-12 { continue }
                let s = p - a
                let u = dot(s, h) / det
                if u < 0 || u > 1 { continue }
                let q = cross(s, e1)
                let v = dot(direction, q) / det
                if v < 0 || u + v > 1 { continue }
                if dot(e2, q) / det > 0 { crossings += 1 }
            }
            return crossings
        }
    }
}
