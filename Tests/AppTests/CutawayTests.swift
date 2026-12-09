import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
import Renderer
import simd

/// The cutaway view (step 19b).
@MainActor @Suite struct CutawayTests {
    /// Every mesh the scene uploads is closed: one closed shell, or several touching (the drilled
    /// calendar ring's wedges). The cut relies on it: where a part is cut, the inside of its far
    /// wall shows through as the cut face, so a hole in a mesh would show as a hole in the cut face.
    @Test func everyDrawnMeshIsClosed() throws {
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        var names: [MeshHandle: String] = [:]
        for options in ExplodedViewTests.optionSets {
            for part in scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options) {
                names[part.item.mesh] = part.name
            }
        }
        var open: [String] = []
        for handle in renderer.uploadedHandles {
            let problems = renderer.uploadedMesh(handle).edgeProblems(touchingShells: true)
            if !problems.isEmpty {
                open.append("\(names[handle] ?? "unnamed \(handle)"): \(problems.count) open edges, e.g. \(problems[0])")
            }
        }
        #expect(open.isEmpty, "\(open.count) open meshes:\n\(open.joined(separator: "\n"))")
    }
}
