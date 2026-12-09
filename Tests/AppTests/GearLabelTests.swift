import Foundation
import Testing
@testable import AntikytheraApp
import Geometry
import Mechanism
import Renderer
import simd

/// Gear labels (step 20b): every gear labelled on each face that can carry one, the text from the
/// data, each label on its own gear's metal and inside no other part, closed for the cutaway, and
/// carried with its gear by the train, evidence and exploded views.
@MainActor @Suite struct GearLabelTests {
    static let later = ExplodedViewTests.later

    /// The gears too small for even their name, with the reason, so a change that loses a label
    /// shows here.
    static let unlabelled: Set = ["b0"]  // 2.6 mm to its roots, with a bore 1.6 mm in radius for the Moon's arbor

    /// Every gear drawn carries its whole mark, on both faces (a crown gear on its back), but the
    /// few too small; a part that isn't a gear carries none.
    @Test func everyGearIsLabelledOnEachFace() throws {
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        let faces = scene.labels.allFaces
        #expect(Set(faces.map(\.spec.label)) == Set(GearLabel.gears.map(\.label)), "every gear, and only gears, has a face to label")
        for face in faces {
            let labels = GearLabels.labels(for: face)
            if Self.unlabelled.contains(face.spec.label) {
                #expect(labels.isEmpty, "\(face.spec.label) now fits a label: take it off the list")
                continue
            }
            #expect(labels.map(\.seenFromBack) == face.faces, "\(face.spec.label): \(labels.map(\.label.text))")
            // With the defaults every one fits the whole mark: a change that shortens one shows here.
            for (_, label) in labels {
                #expect(label.text == GearLabel.texts(for: face.spec)[0], "\(face.spec.label): \(label.text)")
            }
        }
        let parts = scene.labelled(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: .standard))
        let gears = Set(GearLabel.gears.map(\.label)).subtracting(Self.unlabelled)
        // The plates and brackets are labelled too (step 20c, `PartLabelTests`).
        let labelled = parts.filter { $0.label != nil && PartLabel.entry($0.name) == nil }.map(\.name)
        #expect(labelled.count == Set(labelled).count, "a gear labelled twice")
        #expect(Set(labelled) == Set(parts.map(\.name)).intersection(gears))
    }

    /// The full text where the rim allows: on the large gears, the whole mark at the largest size.
    @Test func largeGearsCarryTheWholeMark() throws {
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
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
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        var problems: [String] = []
        // The defaults at two moments; each other set of options once, as it changes only which
        // parts are drawn.
        // The same moments and options the plates' labels are fitted against (`PartLabels`).
        let cases = [(PartLabels.moments[0], ReconstructionOptions.standard)]
            + PartLabels.optionSets.map { (PartLabels.moments[1], $0) }
        for (moment, options) in cases {
            let parts = scene.labelled(scene.parts(at: moment, plates: Set(Plate.allCases), options: options))
            let solids = parts.map { Solid(renderer.uploadedMesh($0.item.mesh), $0.item.transform) }
            for (index, part) in parts.enumerated() {
                guard let label = part.labelItem else { continue }
                let mesh = renderer.uploadedMesh(label.mesh)
                // Each face's slab: its top stands 0.01 mm proud at the label's greatest depth
                // from the gear's middle; the rest is sunk into the gear.
                let top = mesh.positions.map { abs($0.z) }.max()!
                var off = 0, buried: Set<String> = []
                // Points every 0.25 mm along each edge, so a long stroke crossing a hole's
                // corner between its ends is seen.
                var points: [SIMD3<Float>] = []
                for t in stride(from: 0, to: mesh.indices.count, by: 3) {
                    let corners = (0..<3).map { mesh.positions[Int(mesh.indices[t + $0])] }
                    for (a, b) in [(corners[0], corners[1]), (corners[1], corners[2]), (corners[2], corners[0])] {
                        let steps = max(1, Int((simd_length(b - a) / 0.25).rounded(.up)))
                        points += (0..<steps).map { a + (b - a) * Float($0) / Float(steps) }
                    }
                }
                for position in points {
                    let world = label.transform * SIMD4(position, 1)
                    let p = SIMD3(world.x, world.y, world.z)
                    // Below the gear's face (the top less what stands proud) it must be in the
                    // gear; at the top, in nothing else; the side walls between, neither.
                    let depth = abs(position.z)
                    if depth < top - 0.011 {
                        if !solids[index].contains(p) { off += 1 }
                    } else if depth > top - 1e-4 {
                        for (other, solid) in solids.enumerated() where other != index && solid.contains(p) {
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

    /// A label goes where its gear goes: drawn right after it in the same place, pulled apart and
    /// cut with it; left out with it by one train or by hiding the hypothetical parts; in a darker
    /// shade of the gear's color, tinted or not.
    @Test func labelsGoWithTheirGears() throws {
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        let camera = OrbitCamera(.back).camera
        func labelled(_ items: [DrawItem], _ parts: [ScenePart]) -> [(gear: DrawItem, label: DrawItem)] {
            let labels = Set(parts.compactMap(\.label))
            return zip(items, items.dropFirst()).filter { labels.contains($1.mesh) }.map { ($0, $1) }
        }
        let cases: [(EvidenceView, Trains.Output?)] = [(.off, nil), (EvidenceView(tint: true, hidesHypothetical: true), nil), (.off, .saros)]
        for (evidence, train) in cases {
            let parts = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), evidence: evidence, train: train,
                                         exploded: ExplodedView(amount: 1), labels: true)
            let drawn = scene.scene(at: Self.later, camera: camera, plates: Set(Plate.allCases), evidence: evidence, train: train,
                                    exploded: ExplodedView(amount: 1), cutaway: Cutaway(kind: .half, angle: 90, open: 1), labels: true)
            let pairs = labelled(drawn.items, parts)
            let gears = parts.filter { $0.label != nil }
            #expect(pairs.count == gears.count && !pairs.isEmpty)
            for (gear, label) in pairs {
                #expect(gear.transform == label.transform)
                #expect(label.material == GearLabels.material(on: gear.material) && label.material != gear.material)
            }
            #expect(drawn.cut != nil)
            if evidence.hidesHypothetical { #expect(gears.allSatisfy { $0.evidence != .hypothetical }) }
            if let train {
                let names = Trains.drawn(train, options: .standard)
                #expect(gears.allSatisfy { names.contains($0.name) } && gears.contains { $0.name == "e3" })
            }
        }
        // Off, nothing labelled.
        #expect(scene.shownParts(at: Self.later, exploded: .assembled).allSatisfy { $0.label == nil })
    }

    /// A drawn part's closed mesh in the world, for asking whether a point is inside it.
    struct Solid {
        let triangles: [(SIMD3<Float>, SIMD3<Float>, SIMD3<Float>)]
        let low: SIMD3<Float>, high: SIMD3<Float>

        init(_ mesh: Mesh, _ transform: simd_float4x4) {
            let points = mesh.positions.map { p -> SIMD3<Float> in
                let w = transform * SIMD4(p, 1)
                return SIMD3(w.x, w.y, w.z)
            }
            triangles = stride(from: 0, to: mesh.indices.count, by: 3).map {
                (points[Int(mesh.indices[$0])], points[Int(mesh.indices[$0 + 1])], points[Int(mesh.indices[$0 + 2])])
            }
            low = points.reduce(SIMD3(repeating: .infinity)) { simd_min($0, $1) }
            high = points.reduce(SIMD3(repeating: -.infinity)) { simd_max($0, $1) }
        }

        /// Inside, by counting the crossings of a ray in an odd direction, so it never runs along an
        /// edge (Möller–Trumbore for each triangle).
        func contains(_ p: SIMD3<Float>) -> Bool {
            guard all(p .>= low), all(p .<= high) else { return false }
            let direction = simd_normalize(SIMD3<Float>(0.8017, 0.4423, 0.4019))
            var crossings = 0
            for (a, b, c) in triangles {
                let e1 = b - a, e2 = c - a
                let h = simd_cross(direction, e2)
                let det = simd_dot(e1, h)
                if abs(det) < 1e-12 { continue }
                let s = p - a
                let u = simd_dot(s, h) / det
                if u < 0 || u > 1 { continue }
                let q = simd_cross(s, e1)
                let v = simd_dot(direction, q) / det
                if v < 0 || u + v > 1 { continue }
                if simd_dot(e2, q) / det > 0 { crossings += 1 }
            }
            return crossings % 2 == 1
        }
    }
}
