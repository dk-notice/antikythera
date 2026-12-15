import Foundation
import Testing
import Mechanism
@testable import Scene

/// The cutaway view's meshes (step 19b): every mesh closed and facing out, and only the central
/// arbor solid on the axis. Pictures, the window and the command line: AppTests' `CutawayTests`.
@MainActor @Suite struct CutawayTests {
    /// Every mesh the scene builds is closed: one closed shell, or several touching (the drilled
    /// calendar ring's wedges). The cut relies on it: where a part is cut, the inside of its far
    /// wall shows through as the cut face, so a hole in a mesh would show as a hole in the cut face.
    /// And every piece faces out: an inside-out one lights as if seen from behind (the display
    /// rings' arms showed pale until 2026-12-13).
    @Test func everyDrawnMeshIsClosed() throws {
        let scene = try MechanismScene()
        var names: [MeshHandle: String] = [:]
        // With the labels, so theirs are built and checked too (step 20b), the inscriptions'
        // restored letters (step 27e), and in each language, so the English parts' labels are
        // built too (steps 27h, 27i, 27j). Every mesh in the scene's list is checked; this only names them.
        for options in ExplodedViewTests.optionSets {
            for language in LetteringLanguage.allCases {
                for part in scene.labeled(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options,
                                                       restored: true, lettering: language)) {
                    names[part.item.mesh] = part.name
                    if let label = part.label { names[label] = "\(part.name)'s label" }
                }
            }
        }
        var open: [String] = []
        for handle in scene.meshes.handles {
            let problems = scene.meshes[handle].edgeProblems(touchingShells: true)
            if !problems.isEmpty {
                open.append("\(names[handle] ?? "unnamed \(handle)"): \(problems.count) open edges, e.g. \(problems[0])")
            }
        }
        #expect(open.isEmpty, "\(open.count) open meshes:\n\(open.joined(separator: "\n"))")
        let insideOut = scene.meshes.handles.compactMap { handle -> String? in
            let pieces = scene.meshes[handle].insideOutPieces()
            return pieces.isEmpty ? nil : "\(names[handle] ?? "unnamed \(handle)"): \(pieces.count) pieces, e.g. \(pieces[0]) mm³"
        }
        #expect(insideOut.isEmpty, "\(insideOut.count) meshes with inside-out pieces:\n\(insideOut.joined(separator: "\n"))")
    }

    /// Along the central axis, only the central arbor and what is fixed on it is solid: every
    /// tube is hollow and every gear, hub and plate round the axis has a hole no narrower than the
    /// arbor, so the cut shows the arbor inside its tubes and not one part's metal across
    /// another's (step 32; until then the tubes were solid and the gears had no holes). Checked on
    /// the meshes as drawn: between the arbor's ends, no triangle of any other part covers a point
    /// near the axis or one just inside the arbor's surface.
    @Test func onlyTheCentralArborAndWhatIsFixedOnItIsSolidOnTheAxis() throws {
        let scene = try SharedScene.get()
        // b3 turns the arbor; the Moon phase cylinder is on its squared end.
        let fixedOnIt: Set = ["central arbor", "b3", "Moon phase cylinder"]
        // The arbor's sides are flat, 24 to the turn: 0.95 of its radius is inside it all round.
        let inside = Float(BackLayout.centralArborRadius * 0.95)
        let probes: [SIMD2<Float>] = [SIMD2(0.35, 0.2)] + [0.3, 1.9, 3.7, 5.1].map { SIMD2(inside * cos($0), inside * sin($0)) }
        var crossing: Set<String> = []
        for options in ExplodedViewTests.optionSets {
            let lift = FrontDial.lifts(lunarDay: options.calendarRing == .lunar354, dragonHand: options.dragonHand).moon
            let span = Float(FrontDial.arborBack)...Float(FrontDial.cylinderBack + lift)
            for part in scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options) where !fixedOnIt.contains(part.name) {
                let mesh = scene.meshes[part.item.mesh]
                let at = mesh.positions.map { p -> SIMD3<Float> in
                    let q = part.item.transform * SIMD4(p, 1)
                    return SIMD3(q.x, q.y, q.z)
                }
                for t in stride(from: 0, to: mesh.indices.count, by: 3) {
                    let (a, b, c) = (at[Int(mesh.indices[t])], at[Int(mesh.indices[t + 1])], at[Int(mesh.indices[t + 2])])
                    // A probe's weights in the triangle seen along the axis: inside when all are positive.
                    let (u, v) = (SIMD2(b.x - a.x, b.y - a.y), SIMD2(c.x - a.x, c.y - a.y))
                    let area = u.x * v.y - u.y * v.x
                    guard abs(area) > 1e-6 else { continue }
                    for probe in probes {
                        let p = probe - SIMD2(a.x, a.y)
                        let (s, r) = ((p.x * v.y - p.y * v.x) / area, (u.x * p.y - u.y * p.x) / area)
                        guard s > 0, r > 0, s + r < 1 else { continue }
                        if span.contains(a.z + s * (b.z - a.z) + r * (c.z - a.z)) { crossing.insert(part.name) }
                    }
                }
            }
        }
        #expect(crossing.isEmpty, "solid across the central axis: \(crossing.sorted())")
    }

    static let later = ExplodedViewTests.later
}
